import Foundation
import SwiftUI

/// One contiguous block of app usage. The Simulator seeder writes these directly;
/// a future DeviceActivity implementation would report them from the daemon.
struct UsageSession: Identifiable, Codable, Equatable {
    var id: UUID
    var appName: String
    var start: Date
    var end: Date

    var duration: TimeInterval { max(0, end.timeIntervalSince(start)) }
}

/// Fired once a live (or real) usage run crosses its configured threshold.
struct UsageThresholdEvent: Identifiable, Codable, Equatable {
    var id: UUID
    var appName: String
    var thresholdSeconds: Double
    var sessionSeconds: Double
    var cumulativeSeconds: Double
    var reachedAt: Date
}

struct DailyUsage: Identifiable, Equatable {
    let day: Date
    let seconds: Double
    var id: Date { day }
}

struct AppUsage: Identifiable, Equatable {
    let appName: String
    let seconds: Double
    var id: String { appName }
}

/// App Group backed storage for usage sessions, shared with the extensions.
enum UsageLog {
    static func load() -> [UsageSession] {
        guard let data = SharedConfig.defaults.data(forKey: SharedConfig.usageSessionsKey),
              let sessions = try? JSONDecoder().decode([UsageSession].self, from: data) else {
            return []
        }
        return sessions
    }

    static func save(_ sessions: [UsageSession]) {
        if let data = try? JSONEncoder().encode(sessions) {
            SharedConfig.defaults.set(data, forKey: SharedConfig.usageSessionsKey)
        }
    }

    static func clear() {
        SharedConfig.defaults.removeObject(forKey: SharedConfig.usageSessionsKey)
    }
}

@MainActor
final class UsageStore: ObservableObject {
    @Published private(set) var sessions: [UsageSession]

    init(sessions: [UsageSession]? = nil) {
        self.sessions = sessions ?? UsageLog.load()
    }

    // MARK: - Queries

    func totalSeconds(on day: Date) -> Double {
        sessions(on: day).reduce(0) { $0 + $1.duration }
    }

    func totalSeconds(on day: Date, appName: String) -> Double {
        sessions(on: day)
            .filter { $0.appName == appName }
            .reduce(0) { $0 + $1.duration }
    }

    func todayTotalsByApp() -> [AppUsage] {
        let today = Calendar.current.startOfDay(for: Date())
        var totals: [String: Double] = [:]
        for session in sessions(on: today) {
            totals[session.appName, default: 0] += session.duration
        }
        return totals
            .map { AppUsage(appName: $0.key, seconds: $0.value) }
            .sorted { $0.seconds > $1.seconds }
    }

    /// Ascending, ending today.
    func dailyTotals(lastDays: Int) -> [DailyUsage] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var totals: [DailyUsage] = []
        for offset in stride(from: lastDays - 1, through: 0, by: -1) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            totals.append(DailyUsage(day: day, seconds: totalSeconds(on: day)))
        }
        return totals
    }

    // MARK: - Mutations

    /// Replaces every session recorded on `day` with `newSessions`.
    func replaceSessions(_ newSessions: [UsageSession], on day: Date) {
        let calendar = Calendar.current
        sessions.removeAll { calendar.isDate($0.start, inSameDayAs: day) }
        sessions.append(contentsOf: newSessions)
        persist()
    }

    /// Grows (or creates) one session so that it spans from `now - elapsed` to `now`,
    /// which keeps accelerated runs inside the past instead of running into the future.
    func upsertLiveSession(id: UUID, appName: String, elapsed: Double, now: Date = Date()) {
        if let index = sessions.firstIndex(where: { $0.id == id }) {
            sessions[index].start = now.addingTimeInterval(-elapsed)
            sessions[index].end = now
        } else {
            sessions.append(
                UsageSession(
                    id: id,
                    appName: appName,
                    start: now.addingTimeInterval(-elapsed),
                    end: now
                )
            )
        }
        persist()
    }

    func clear() {
        sessions.removeAll()
        UsageLog.clear()
    }

    private func persist() {
        UsageLog.save(sessions)
    }

    private func sessions(on day: Date) -> [UsageSession] {
        let calendar = Calendar.current
        return sessions.filter { calendar.isDate($0.start, inSameDayAs: day) }
    }
}
