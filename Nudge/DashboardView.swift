import FamilyControls
import SwiftUI

struct DashboardView: View {
    @StateObject private var store = NudgeStore()
    @StateObject private var usage = UsageStore()
    #if targetEnvironment(simulator)
    @StateObject private var seeder = SimulatorActivitySeeder()
    #endif

    @State private var isFamilyPickerPresented = false
    @State private var isCreatingNewRule = false
    @State private var editingRule: NudgeRule?
    @State private var previewingRule: NudgeRule?
    @State private var prefillAppName: String? = nil
    @State private var prefillIconSystemName: String? = nil
    @State private var prefillIconStyle: NudgeIconStyle? = nil
    #if targetEnvironment(simulator)
    @State private var isDebugMenuPresented = false
    #endif

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    statusRow
                    usageSection

                    if store.rules.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("No nudges yet.")
                                .font(.system(size: 15))
                                .foregroundColor(SereneColor.onSurfaceVariant)

                            Button("Add one") {
                                addNewRule()
                            }
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(SereneColor.primary)
                        }
                        .padding(.vertical, 24)
                    } else {
                        nudgeList
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 32)
            }
            .background(SereneColor.surface.ignoresSafeArea())
            .navigationTitle("Nudge")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 14) {
                        Button {
                            isFamilyPickerPresented = true
                        } label: {
                            Image(systemName: "apps.iphone")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(SereneColor.onSurfaceVariant)
                        }
                        .accessibilityLabel("Choose apps")

                        debugMenuButton

                        Button {
                            addNewRule()
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundColor(SereneColor.onSurface)
                        }
                        .accessibilityLabel("Add nudge")
                    }
                }
            }
        }
        .tint(SereneColor.primary)
        .sheet(isPresented: $isCreatingNewRule) {
            NudgeEditorSheet(
                store: store,
                rule: nil,
                prefillAppName: prefillAppName,
                prefillIconSystemName: prefillIconSystemName,
                prefillIconStyle: prefillIconStyle
            )
        }
        .sheet(item: $editingRule) { rule in
            NudgeEditorSheet(store: store, rule: rule)
        }
        .fullScreenCover(item: $previewingRule) { rule in
            ShieldPreviewView(rule: rule) { outcome in
                store.recordIntervention(for: rule, outcome: outcome)
            }
        }
        .modifier(ActivityPickerHost(store: store, isPresented: $isFamilyPickerPresented))
        .modifier(debugMenuModifier)
        .onAppear {
            configureSeeder()
        }
    }

    // MARK: - Simulator-only wiring

    private var usageSection: some View {
        #if targetEnvironment(simulator)
        return SimulatorScreenTimeSection(
            usage: usage,
            seeder: seeder,
            store: store,
            showDebugMenu: $isDebugMenuPresented,
            onOpenApp: { openSimulatedApp($0) }
        )
        #else
        return EmptyView()
        #endif
    }

    private var debugMenuButton: some View {
        #if targetEnvironment(simulator)
        return Button {
            isDebugMenuPresented = true
        } label: {
            Image(systemName: "wrench.and.screwdriver")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(SereneColor.onSurfaceVariant)
        }
        .accessibilityLabel("Simulator debug menu")
        #else
        return EmptyView()
        #endif
    }

    private var debugMenuModifier: some ViewModifier {
        #if targetEnvironment(simulator)
        return SimulatorDebugMenuHost(
            isPresented: $isDebugMenuPresented,
            store: store,
            usage: usage,
            seeder: seeder
        )
        #else
        return PassthroughModifier()
        #endif
    }

    @MainActor
    private func configureSeeder() {
        #if targetEnvironment(simulator)
        seeder.onThresholdReached = { event in
            store.recordUsageThreshold(event)
        }
        #endif
    }

    private func addNewRule() {
        resetPrefill()
        #if targetEnvironment(simulator)
        if store.simulatorSelection.count == 1,
           let name = store.simulatorSelection.first,
           let app = SimulatorDummyApp.named(name) {
            prefillAppName = app.name
            prefillIconSystemName = app.symbol
            prefillIconStyle = app.style
        }
        #endif
        isCreatingNewRule = true
    }

    private func resetPrefill() {
        prefillAppName = nil
        prefillIconSystemName = nil
        prefillIconStyle = nil
    }

    /// Tapping an app in the Screen Time breakdown: show the shield for the nudge
    /// that guards it, otherwise start a new nudge prefilled with that app.
    #if targetEnvironment(simulator)
    private func openSimulatedApp(_ tappedAppName: String) {
        if let rule = store.rules.first(where: {
            $0.appName.caseInsensitiveCompare(tappedAppName) == .orderedSame
        }) {
            if rule.isEnabled {
                previewingRule = rule
            } else {
                editingRule = rule
            }
            return
        }

        resetPrefill()
        prefillAppName = tappedAppName
        if let app = SimulatorDummyApp.named(tappedAppName) {
            prefillIconSystemName = app.symbol
            prefillIconStyle = app.style
        }
        isCreatingNewRule = true
    }
    #endif

    private var statusText: String {
        let count = store.selectedCount

        if store.isAuthorized {
            return count > 0
                ? "\(count) selected"
                : "Screen Time ready · Choose apps"
        }

        let base = store.authorizationStatusText == "Simulator Mode"
            ? "Preview mode"
            : "Enable Screen Time"

        return count > 0 ? "\(base) · \(count) selected" : base
    }

    @ViewBuilder
    private var statusRow: some View {
        if store.isAuthorized {
            HStack(spacing: 8) {
                Circle()
                    .fill(SereneColor.primary)
                    .frame(width: 6, height: 6)

                Text(statusText)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(SereneColor.onSurfaceVariant)

                Spacer()
            }
            .padding(.vertical, 12)
            .overlay(alignment: .bottom) {
                Divider()
            }
        } else {
            Button {
                Task {
                    await store.requestAuthorization()
                }
            } label: {
                HStack {
                    Text(statusText)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(SereneColor.onSurfaceVariant)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(SereneColor.outline)
                }
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .overlay(alignment: .bottom) {
                Divider()
            }
        }
    }

    private var nudgeList: some View {
        VStack(spacing: 0) {
            ForEach(Array(store.rules.enumerated()), id: \.element.id) { index, rule in
                nudgeRow(rule)
                if index < store.rules.count - 1 {
                    Divider()
                }
            }
        }
    }

    private func nudgeRow(_ rule: NudgeRule) -> some View {
        HStack(alignment: .top, spacing: 16) {
            ruleIcon(rule)

            Button {
                editingRule = rule
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(rule.appName)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(SereneColor.onSurface)

                    Text(rule.message)
                        .font(.system(size: 14))
                        .foregroundColor(SereneColor.onSurfaceVariant)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Toggle(
                "",
                isOn: Binding(
                    get: { rule.isEnabled },
                    set: { _ in store.toggleRule(rule) }
                )
            )
            .labelsHidden()
            .tint(SereneColor.primary)
        }
        .padding(.vertical, 14)
        .opacity(rule.isEnabled ? 1.0 : 0.55)
        .contextMenu {
            Button {
                previewingRule = rule
            } label: {
                Label("Preview Shield", systemImage: "eye")
            }

            Button(role: .destructive) {
                store.deleteRule(rule)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private func ruleIcon(_ rule: NudgeRule) -> some View {
        Image(systemName: rule.iconSystemName)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(rule.iconStyle.foregroundColor)
            .frame(width: 32, height: 32)
            .background {
                rule.iconStyle.backgroundView
            }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
