#if targetEnvironment(simulator)
import SwiftUI

/// Simulator replacement for `FamilyActivityPicker`.
///
/// The real picker cannot enumerate installed applications on the Simulator (it only
/// ever shows categories), which makes it useless for testing. This sheet selects
/// dummy app names instead; they feed the status line, the Screen Time section and
/// the debug menu's threshold target.
struct SimulatorAppPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NudgeStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(SimulatorDummyApp.all) { app in
                        Button {
                            toggle(app)
                        } label: {
                            row(for: app)
                        }
                    }
                } header: {
                    Text("Dummy apps")
                } footer: {
                    Text("The real Family Activity Picker cannot list apps on the Simulator, so these stand-ins are used for selection, seeding and threshold tests.")
                }

                Section {
                    Button("Select all dummy apps") {
                        store.simulatorSelection = Set(SimulatorDummyApp.all.map(\.name))
                    }
                    Button("Clear selection", role: .destructive) {
                        store.simulatorSelection.removeAll()
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Choose apps")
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
        let isSelected = store.simulatorSelection.contains(app.name)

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

    private func toggle(_ app: SimulatorDummyApp) {
        if store.simulatorSelection.contains(app.name) {
            store.simulatorSelection.remove(app.name)
        } else {
            store.simulatorSelection.insert(app.name)
        }
    }
}
#endif
