#if targetEnvironment(simulator)
import SwiftUI

/// Simulator-only Screen Time surface: daily summary, weekly chart, per-app
/// breakdown, live simulation banner and the nudges the threshold handler
/// triggered. Compiled out of physical device builds.
struct SimulatorScreenTimeSection: View {
    @ObservedObject var usage: UsageStore
    @ObservedObject var seeder: SimulatorActivitySeeder
    @ObservedObject var store: NudgeStore
    @Binding var showDebugMenu: Bool
    /// Invoked when a per-app row is tapped; the dashboard either previews the
    /// nudge guarding that app or starts a new one prefilled with it.
    var onOpenApp: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header

            if usage.sessions.isEmpty {
                            emptyState
                        } else {
                            weekChart
                            appBreakdown
                            if !store.interventions.isEmpty {
                                recentTriggers
                            }
                        }

            if seeder.isLiveSimulating {
                liveBanner
            }
        }
        .padding(.vertical, 16)
        .overlay(alignment: .bottom) {
            Divider()
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Screen Time")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(SereneColor.onSurfaceVariant)

            Spacer()

            Text(formatSimDuration(usage.totalSeconds(on: Date())))
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(SereneColor.onSurface)
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("No usage data yet.")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(SereneColor.onSurface)

            Text("Seed simulated Screen Time to populate the chart, the per-app list and threshold triggers.")
                .font(.system(size: 13))
                .foregroundColor(SereneColor.onSurfaceVariant)
                .fixedSize(horizontal: false, vertical: true)

            Button("Seed sample data") {
                showDebugMenu = true
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(SereneColor.primary)
            .padding(.top, 4)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var weekChart: some View {
        let totals = usage.dailyTotals(lastDays: 7)
        let maxSeconds = max(totals.map(\.seconds).max() ?? 0, 1)
        let calendar = Calendar.current

        return HStack(alignment: .bottom, spacing: 8) {
            ForEach(totals) { item in
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(SereneColor.primary.opacity(item.seconds > 0 ? 0.85 : 0.18))
                        .frame(height: max(4, 60 * item.seconds / maxSeconds))

                    Text(weekdaySymbol(for: item.day, calendar: calendar))
                        .font(.system(size: 10))
                        .foregroundColor(SereneColor.outline)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var appBreakdown: some View {
        VStack(spacing: 10) {
            ForEach(usage.todayTotalsByApp()) { item in
                Button {
                    onOpenApp(item.appName)
                } label: {
                    HStack(spacing: 10) {
                        appIcon(for: item.appName)

                        Text(item.appName)
                            .font(.system(size: 15))
                            .foregroundColor(SereneColor.onSurface)

                        if hasNudge(for: item.appName) {
                            Image(systemName: "bell.badge.fill")
                                .font(.system(size: 10))
                                .foregroundColor(SereneColor.primary)
                        }

                        Spacer()

                        Text(formatSimDuration(item.seconds))
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(SereneColor.onSurfaceVariant)

                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(SereneColor.outline)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var recentTriggers: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recent triggers")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(SereneColor.onSurfaceVariant)

            ForEach(Array(store.interventions.prefix(5))) { entry in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "bell.badge")
                        .font(.system(size: 12))
                        .foregroundColor(SereneColor.primary)
                        .frame(width: 16)
                        .padding(.top, 2)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.appName)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(SereneColor.onSurface)

                        Text(entry.outcome)
                            .font(.system(size: 12))
                            .foregroundColor(SereneColor.onSurfaceVariant)
                    }

                    Spacer()

                    Text(entry.timestamp, style: .time)
                        .font(.system(size: 12))
                        .foregroundColor(SereneColor.outline)
                }
            }
        }
    }

    private var liveBanner: some View {
        HStack(spacing: 12) {
            ProgressView()
                .tint(SereneColor.primary)

            VStack(alignment: .leading, spacing: 2) {
                Text("Simulating \(seeder.liveAppName ?? "app")")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(SereneColor.onSurface)

                Text("\(formatSimDuration(seeder.liveElapsedSeconds)) of \(formatSimDuration(seeder.liveThresholdSeconds))")
                    .font(.system(size: 12))
                    .foregroundColor(SereneColor.onSurfaceVariant)
            }

            Spacer()

            Button("Stop") {
                seeder.stopLiveSimulation()
            }
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(SereneColor.error)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(SereneColor.surfaceContainer)
        )
    }

    private func hasNudge(for appName: String) -> Bool {
        store.rules.contains {
            $0.isEnabled && $0.appName.caseInsensitiveCompare(appName) == .orderedSame
        }
    }

    private func appIcon(for appName: String) -> some View {
        let app = SimulatorDummyApp.named(appName)

        return Image(systemName: app?.symbol ?? "app.fill")
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white)
            .frame(width: 26, height: 26)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill((app?.tint ?? SereneColor.outline).opacity(0.9))
            )
    }

    private func weekdaySymbol(for day: Date, calendar: Calendar) -> String {
        let symbols = calendar.veryShortWeekdaySymbols
        let index = calendar.component(.weekday, from: day) - 1
        guard index >= 0, index < symbols.count else { return "" }
        return symbols[index]
    }
}
#endif
