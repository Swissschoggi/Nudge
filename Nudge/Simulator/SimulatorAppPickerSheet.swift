#if targetEnvironment(simulator)
import SwiftUI

/// Simulator replacement for `FamilyActivityPicker`.
///
/// The real picker cannot enumerate installed applications on the Simulator (it only
/// ever shows categories), which makes it useless for testing. This sheet selects
/// dummy app names instead; they feed the status line, the Screen Time section and
/// the debug menu's threshold target.
///
/// Two modes:
/// - multi-select (default): fills `store.simulatorSelection`, the global monitoring set.
/// - single-select (`onPick` set): picks the target app of one nudge rule.
struct SimulatorAppPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NudgeStore

    /// The rule's current target, shown as checked in single-select mode.
    var currentAppName: String? = nil
    /// Non-nil switches the sheet into single-select rule-target mode.
    var onPick: ((SimulatorDummyApp) -> Void)? = nil

    private var isSingleSelect: Bool { onPick != nil }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(SimulatorDummyApp.all) { app in
                        Button {
                            pickOrToggle(app)
                        } label: {
                            row(for: app)
                        }
                    }
                } header: {
                    Text("Dummy apps")
                } footer: {
                    Text(isSingleSelect
                         ? "The real Family Activity Picker cannot list apps on the Simulator, so these stand-ins are used. Picking one sets which app this nudge guards."
                         : "The real Family Activity Picker cannot list apps on the Simulator, so these stand-ins are used for selection, seeding and threshold tests.")
                }

                if !isSingleSelect {
                    Section {
                        Button("Select all dummy apps") {
                            store.simulatorSelection = Set(SimulatorDummyApp.all.map(\.name))
                        }
                        Button("Clear selection", role: .destructive) {
                            store.simulatorSelection.removeAll()
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(isSingleSelect ? "Choose app" : "Choose apps")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(SereneColor.primary)
                }
            }
        }
        .tint(SereneColor.primary)
    }

    private func row(for app: SimulatorDummyApp) -> some View {
        let isSelected = isSingleSelect
            ? currentAppName == app.name
            : store.simulatorSelection.contains(app.name)

        return HStack(spacing: 12) {
            Image(systemName: app.symbol)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white)
                .frame(width: 30, height: 30)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(app.tint)
                )

            Text(app.name)
                .font(.system(size: 16))
                .foregroundColor(SereneColor.onSurface)

            Spacer()

            if isSelected {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(SereneColor.primary)
            }
        }
        .contentShape(Rectangle())
    }

    private func pickOrToggle(_ app: SimulatorDummyApp) {
        if let onPick {
            onPick(app)
            dismiss()
            return
        }

        if store.simulatorSelection.contains(app.name) {
            store.simulatorSelection.remove(app.name)
        } else {
            store.simulatorSelection.insert(app.name)
        }
    }
}

/// Simulator-only host that presents the single-select picker and writes the chosen
/// app into both the rule (via `onPick`) and the global monitoring selection.
struct RuleTargetPickerHost: ViewModifier {
    @ObservedObject var store: NudgeStore
    @Binding var isPresented: Bool
    var currentAppName: String? = nil
    var onPick: (String) -> Void

    func body(content: Content) -> some View {
        content.sheet(isPresented: $isPresented) {
            SimulatorAppPickerSheet(
                store: store,
                currentAppName: currentAppName,
                onPick: { app in
                    store.simulatorSelection.insert(app.name)
                    onPick(app.name)
                }
            )
        }
    }
}
#endif
