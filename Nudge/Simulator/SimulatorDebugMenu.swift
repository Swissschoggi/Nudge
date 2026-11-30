#if targetEnvironment(simulator)
import SwiftUI

/// Attaches the Simulator-only debug sheet to any view.
struct SimulatorDebugMenuHost: ViewModifier {
    @Binding var isPresented: Bool
    @ObservedObject var store: NudgeStore
    @ObservedObject var usage: UsageStore
    @ObservedObject var seeder: SimulatorActivitySeeder

    func body(content: Content) -> some View {
        content.sheet(isPresented: $isPresented) {
            SimulatorDebugMenuSheet(store: store, usage: usage, seeder: seeder)
        }
    }
}

/// Toolbar-reachable menu with the three seeding/threshold actions plus live state.
struct SimulatorDebugMenuSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NudgeStore
    @ObservedObject var usage: UsageStore
    @ObservedObject var seeder: SimulatorActivitySeeder

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        seeder.seedLaunchReadyDataset(in: usage)
                        dismiss()
                    } label: {
                        actionRow(
                            title: "Seed Today's Usage (2h 45m across 4 apps)",
                            detail: "Also backfills the previous 6 days",
                            symbol: "calendar.badge.plus",
                            tint: SereneColor.primary
                        )
                    }

                    Button {
                        seeder.simulateOneMinuteThresholdHit(appName: targetAppName, usage: usage)
                        dismiss()
                    } label: {
                        actionRow(
                            title: "Simulate 1-Min Threshold Hit (in 5s)",
                            detail: "4s countdown + 1s at 60x · target: \(targetAppName)",
                            symbol: "timer",
                            tint: SereneColor.secondary
                        )
                    }

                    Button(role: .destructive) {
                        seeder.resetAll(in: usage)
                        dismiss()
                    } label: {
                        actionRow(
                            title: "Reset All Seeded Data",
                            detail: "Clears usage sessions and threshold events",
                            symbol: "trash",
                            tint: SereneColor.error
                        )
                    }
                } header: {
                    Text("Actions")
                }

                Section {
                    if seeder.isLiveSimulating {
                        HStack {
                            Text(seeder.liveAppName ?? "Running")
                                .font(.system(size: 15))
                                .foregroundColor(SereneColor.onSurface)

                            Spacer()

                            Text("\(formatSimDuration(seeder.liveElapsedSeconds)) / \(formatSimDuration(seeder.liveThresholdSeconds))")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(SereneColor.onSurfaceVariant)
                        }
                    } else {
                        Text("Idle")
                            .foregroundColor(SereneColor.outline)
                    }
                } header: {
                    Text("Live simulation")
                }

                Section {
                    if seeder.thresholdEvents.isEmpty {
                        Text("None yet")
                            .foregroundColor(SereneColor.outline)
                    } else {
                        ForEach(seeder.thresholdEvents) { event in
                            VStack(alignment: .leading, spacing: 3) {
                                Text(event.appName)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(SereneColor.onSurface)

                                Text("Hit \(formatSimDuration(event.thresholdSeconds)) · total \(formatSimDuration(event.cumulativeSeconds))")
                                    .font(.system(size: 12))
                                    .foregroundColor(SereneColor.onSurfaceVariant)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                } header: {
                    Text("Threshold events")
                }

                Section {
                    Text("Family Controls cannot run on the Simulator, so shield application and real DeviceActivity daemons are never touched here. Everything on this screen writes to the App Group instead.")
                        .font(.system(size: 12))
                        .foregroundColor(SereneColor.outline)
                } header: {
                    Text("About")
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Simulator Debug")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(SereneColor.primary)
                }
            }
        }
        .tint(SereneColor.primary)
    }

    /// Prefer an app the tester actually picked, otherwise the first dummy app.
    private var targetAppName: String {
        SimulatorDummyApp.all.first {
            store.simulatorSelection.contains($0.name)
        }?.name ?? SimulatorDummyApp.all[0].name
    }

    private func actionRow(title: String, detail: String, symbol: String, tint: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(tint)
                .frame(width: 30, height: 30)
                .background(
                    Circle()
                        .fill(tint.opacity(0.14))
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(SereneColor.onSurface)
                    .multilineTextAlignment(.leading)

                Text(detail)
                    .font(.system(size: 12))
                    .foregroundColor(SereneColor.onSurfaceVariant)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding(.vertical, 4)
    }
}
#endif
