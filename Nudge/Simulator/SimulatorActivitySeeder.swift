#if targetEnvironment(simulator)
import Foundation
import SwiftUI

/// Simulator-only Screen Time stand-in. Nothing in this file is compiled for a
/// physical device.
///
/// Two modes:
/// 1. **Instant historical seed** — writes pre-generated daily/weekly sessions into
///    App Group storage (`UsageLog`) so charts, lists and summaries render on launch.
/// 2. **Live accelerated timer** — accrues usage of a dummy app in real time at an
///    accelerated rate (default: 1 real second = 1 simulated minute) and fires
///    `onThresholdReached` exactly once when the target duration is hit.
@MainActor
final class SimulatorActivitySeeder: ObservableObject {

    struct Config {
        /// Simulated seconds accrued per real second (60 == 1 real second = 1 simulated minute).
        var secondsPerSecond: Double = 60
        /// Length of one timer tick, in real seconds.
        var tickSeconds: Double = 0.25
    }

    struct SeedSessionPlan {
        var startMinuteOfDay: Int
        var minutes: Int
    }

    struct SeedAppPlan {
        var appName: String
        var sessions: [SeedSessionPlan]
    }

    var config = Config()

    /// Today's fixture: 2h 45m (165 min) across 4 apps.
    var todaySeedPlan: [SeedAppPlan] = [
        SeedAppPlan(appName: "YouTube", sessions: [
            SeedSessionPlan(startMinuteOfDay: 9 * 60 + 10, minutes: 25),
            SeedSessionPlan(startMinuteOfDay: 13 * 60 + 5, minutes: 20),
            SeedSessionPlan(startMinuteOfDay: 21 * 60 + 30, minutes: 15)
        ]),
        SeedAppPlan(appName: "Instagram", sessions: [
            SeedSessionPlan(startMinuteOfDay: 8 * 60 + 40, minutes: 15),
            SeedSessionPlan(startMinuteOfDay: 12 * 60 + 30, minutes: 15),
            SeedSessionPlan(startMinuteOfDay: 18 * 60 + 45, minutes: 15)
        ]),
        SeedAppPlan(appName: "Safari", sessions: [
            SeedSessionPlan(startMinuteOfDay: 10 * 60 + 5, minutes: 20),
            SeedSessionPlan(startMinuteOfDay: 16 * 60, minutes: 15)
        ]),
        SeedAppPlan(appName: "X", sessions: [
            SeedSessionPlan(startMinuteOfDay: 7 * 60 + 55, minutes: 10),
            SeedSessionPlan(startMinuteOfDay: 20 * 60 + 10, minutes: 15)
        ])
    ]

    @Published private(set) var isLiveSimulating = false
    @Published private(set) var liveAppName: String?
    @Published private(set) var liveElapsedSeconds: Double = 0
    @Published private(set) var liveThresholdSeconds: Double = 0
    @Published private(set) var thresholdEvents: [UsageThresholdEvent] = []

    /// Wired up by `DashboardView` so threshold hits land in `NudgeStore`.
    var onThresholdReached: (@MainActor (UsageThresholdEvent) -> Void)?

    private var liveTask: Task<Void, Never>?
    private var liveGeneration = 0

    // MARK: - Mode 1: Instant historical seed

    /// Seeds today with 2h 45m of usage spread across 4 dummy apps.
    func seedTodayUsage(in usage: UsageStore) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        var seeded: [UsageSession] = []
        for plan in todaySeedPlan {
            for slot in plan.sessions {
                seeded.append(
                    makeSession(
                        appName: plan.appName,
                        day: today,
                        startMinuteOfDay: slot.startMinuteOfDay,
                        minutes: slot.minutes
                    )
                )
            }
        }
        usage.replaceSessions(seeded, on: today)
    }

    /// Seeds the six days before today with deterministic pseudo-random usage so the
    /// weekly chart has history without ever depending on a physical device.
    func seedWeekHistory(in usage: UsageStore) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let appNames = SimulatorDummyApp.all.map(\.name)
        let anchors = [8 * 60 + 30, 13 * 60 + 15, 19 * 60 + 45]

        for offset in 1...6 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }

            var rng = SeededRandom(seed: UInt64(offset) &* 9_973 &+ 17)
            var seeded: [UsageSession] = []

            for appName in appNames {
                let totalMinutes = 12 + Int(rng.next() % 70)
                let chunkCount = 2 + Int(rng.next() % 2)
                let base = totalMinutes / chunkCount
                var remainder = totalMinutes % chunkCount

                for chunk in 0..<chunkCount {
                    var minutes = base
                    if remainder > 0 {
                        minutes += 1
                        remainder -= 1
                    }
                    guard minutes > 0 else { continue }

                    let jitter = Int(rng.next() % 45)
                    let anchor = anchors[min(chunk, anchors.count - 1)]
                    seeded.append(
                        makeSession(
                            appName: appName,
                            day: day,
                            startMinuteOfDay: anchor + jitter,
                            minutes: minutes
                        )
                    )
                }
            }
            usage.replaceSessions(seeded, on: day)
        }
    }

    /// What the debug menu's "Seed Today's Usage" action calls: history first so the
    /// chart is populated, then today's fixture on top.
    func seedLaunchReadyDataset(in usage: UsageStore) {
        seedWeekHistory(in: usage)
        seedTodayUsage(in: usage)
    }

    // MARK: - Mode 2: Live accelerated timer

    /// Starts an accelerated run for `appName`.
    ///
    /// - Parameters:
    ///   - thresholdSeconds: fires `onThresholdReached` once this many *simulated*
    ///     seconds have accrued in this run.
    ///   - secondsPerSecond: simulated seconds per real second (60 = 1 real second
    ///     is one simulated minute).
    ///   - delaySeconds: real seconds to wait before accruing starts.
    func startLiveSimulation(
        appName: String,
        thresholdSeconds: Double,
        secondsPerSecond: Double? = nil,
        delaySeconds: Double = 0,
        usage: UsageStore
    ) {
        stopLiveSimulation()

        let rate = secondsPerSecond ?? config.secondsPerSecond
        let tick = config.tickSeconds

        liveGeneration += 1
        let generation = liveGeneration

        isLiveSimulating = true
        liveAppName = appName
        liveElapsedSeconds = 0
        liveThresholdSeconds = thresholdSeconds

        liveTask = Task { @MainActor in
            defer {
                // Only the run that still owns the generator may clear the state,
                // otherwise a superseded task would blank out its replacement.
                if generation == self.liveGeneration {
                    self.isLiveSimulating = false
                    self.liveTask = nil
                }
            }

            if delaySeconds > 0 {
                try? await Task.sleep(nanoseconds: UInt64(delaySeconds * 1_000_000_000))
            }
            guard !Task.isCancelled, generation == self.liveGeneration else { return }

            let sessionId = UUID()
            var elapsed: Double = 0

            while !Task.isCancelled, generation == self.liveGeneration {
                try? await Task.sleep(nanoseconds: UInt64(tick * 1_000_000_000))
                guard !Task.isCancelled, generation == self.liveGeneration else { break }

                elapsed += tick * rate
                self.liveElapsedSeconds = elapsed
                usage.upsertLiveSession(id: sessionId, appName: appName, elapsed: elapsed)

                if elapsed >= thresholdSeconds {
                    let event = UsageThresholdEvent(
                        id: UUID(),
                        appName: appName,
                        thresholdSeconds: thresholdSeconds,
                        sessionSeconds: elapsed,
                        cumulativeSeconds: usage.totalSeconds(on: Date(), appName: appName),
                        reachedAt: Date()
                    )
                    self.thresholdEvents.insert(event, at: 0)
                    self.onThresholdReached?(event)
                    break
                }
            }
        }
    }

    /// Debug menu action: a 60-second threshold that lands exactly 5 real seconds
    /// after the tap (4s countdown + 1s of accrual at 60x).
    func simulateOneMinuteThresholdHit(appName: String, usage: UsageStore) {
        startLiveSimulation(
            appName: appName,
            thresholdSeconds: 60,
            secondsPerSecond: 60,
            delaySeconds: 4,
            usage: usage
        )
    }

    func stopLiveSimulation() {
        liveGeneration += 1
        liveTask?.cancel()
        liveTask = nil
        isLiveSimulating = false
        liveAppName = nil
        liveElapsedSeconds = 0
        liveThresholdSeconds = 0
    }

    // MARK: - Reset

    /// Clears every seeded session and threshold event. Rules and intervention
    /// history belong to the user, so they are left alone.
    func resetAll(in usage: UsageStore) {
        stopLiveSimulation()
        thresholdEvents.removeAll()
        usage.clear()
    }

    // MARK: - Helpers

    private func makeSession(appName: String, day: Date, startMinuteOfDay: Int, minutes: Int) -> UsageSession {
        let start = day.addingTimeInterval(TimeInterval(startMinuteOfDay * 60))
        return UsageSession(
            id: UUID(),
            appName: appName,
            start: start,
            end: start.addingTimeInterval(TimeInterval(minutes * 60))
        )
    }
}

/// Deterministic SplitMix64-style generator: the same seed always yields the same
/// week of fixtures, so screenshots and tests stay reproducible.
private struct SeededRandom {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
    }

    mutating func next() -> UInt64 {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return state
    }
}
#endif
