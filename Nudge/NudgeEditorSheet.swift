import FamilyControls
import SwiftUI

struct NudgeEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NudgeStore

    let existingRule: NudgeRule?

    @State private var appName: String
    @State private var categoryLabel: String
    @State private var iconSystemName: String
    @State private var iconStyle: NudgeIconStyle
    @State private var message: String
    @State private var isEnabled: Bool
    @State private var holdToUnlock: Bool

    @State private var isFamilyPickerPresented = false
    @State private var showDeleteConfirmation = false
    @State private var previewRule: NudgeRule?

    private let maxMessageLength = 120

    init(
        store: NudgeStore,
        rule: NudgeRule?,
        prefillAppName: String? = nil,
        prefillIconSystemName: String? = nil,
        prefillIconStyle: NudgeIconStyle? = nil
    ) {
        self.store = store
        self.existingRule = rule
        _appName = State(initialValue: rule?.appName ?? prefillAppName ?? "")
        _categoryLabel = State(initialValue: rule?.categoryLabel ?? "App")
        _iconSystemName = State(initialValue: rule?.iconSystemName ?? prefillIconSystemName ?? "bell.badge")
        _iconStyle = State(initialValue: rule?.iconStyle ?? prefillIconStyle ?? .indigo)
        _message = State(initialValue: rule?.message ?? "")
        _isEnabled = State(initialValue: rule?.isEnabled ?? true)
        _holdToUnlock = State(initialValue: rule?.holdToUnlock ?? false)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    TextField("App name", text: $appName)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(SereneColor.onSurface)
                        .textInputAutocapitalization(.words)

                    messageSection

                    VStack(alignment: .leading, spacing: 16) {
                        Toggle("Active", isOn: $isEnabled)
                        Toggle("3s pause before opening", isOn: $holdToUnlock)
                    }
                    .font(.system(size: 15))
                    .tint(SereneColor.primary)

                    VStack(alignment: .leading, spacing: 14) {
                        Button("Choose from Screen Time") {
                            isFamilyPickerPresented = true
                        }

                        Button("Preview Shield") {
                            previewRule = makeRule()
                        }

                        if existingRule != nil {
                            Button("Delete Nudge", role: .destructive) {
                                showDeleteConfirmation = true
                            }
                            .foregroundColor(SereneColor.error)
                        }
                    }
                    .font(.system(size: 15))
                    .foregroundColor(SereneColor.primary)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(SereneColor.surface.ignoresSafeArea())
            .navigationTitle(existingRule == nil ? "New nudge" : "Edit nudge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(SereneColor.onSurfaceVariant)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveRule()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(SereneColor.primary)
                }
            }
            .modifier(appPickerModifier)
            .fullScreenCover(item: $previewRule) { draft in
                ShieldPreviewView(rule: draft) { outcome in
                    store.recordIntervention(for: draft, outcome: outcome)
                }
            }
            .alert("Delete nudge?", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    if let existingRule = existingRule {
                        store.deleteRule(existingRule)
                    }
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private var messageSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Reminder")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(SereneColor.onSurfaceVariant)

                Spacer()

                Text("\(message.count)/\(maxMessageLength)")
                    .font(.system(size: 11))
                    .foregroundColor(SereneColor.outline)
            }

            ZStack(alignment: .topLeading) {
                if message.isEmpty {
                    Text("Before you open…")
                        .font(.system(size: 16))
                        .foregroundColor(SereneColor.outline)
                        .padding(.top, 8)
                        .padding(.leading, 4)
                }

                TextEditor(text: $message)
                    .font(.system(size: 16))
                    .foregroundColor(SereneColor.onSurface)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 110)
                    .onChange(of: message) { updated in
                        if updated.count > maxMessageLength {
                            message = String(updated.prefix(maxMessageLength))
                        }
                    }
            }
        }
    }

    /// - Simulator: single-select picker that sets this rule's target app (name,
    ///   symbol, icon style) and registers it in the monitoring selection.
    /// - Device: the real `FamilyActivityPicker`, which fills the global selection.
    private var appPickerModifier: some ViewModifier {
        #if targetEnvironment(simulator)
        return RuleTargetPickerHost(
            store: store,
            isPresented: $isFamilyPickerPresented,
            currentAppName: appName.isEmpty ? nil : appName,
            onPick: { name in
                guard let app = SimulatorDummyApp.named(name) else { return }
                appName = app.name
                iconSystemName = app.symbol
                iconStyle = app.style
            }
        )
        #else
        return ActivityPickerHost(store: store, isPresented: $isFamilyPickerPresented)
        #endif
    }

    private func makeRule() -> NudgeRule {
        let cleanName = appName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        return NudgeRule(
            id: existingRule?.id ?? UUID(),
            appName: cleanName.isEmpty ? "App" : cleanName,
            categoryLabel: categoryLabel,
            iconSystemName: iconSystemName,
            iconStyle: iconStyle,
            message: cleanMessage.isEmpty ? "Take a calm breath before continuing." : cleanMessage,
            isEnabled: isEnabled,
            cooldown: existingRule?.cooldown ?? .fifteenMinutes,
            hapticEnabled: existingRule?.hapticEnabled ?? true,
            holdToUnlock: holdToUnlock
        )
    }

    private func saveRule() {
        store.upsertRule(makeRule())
        dismiss()
    }
}
