import FamilyControls
import SwiftUI

struct NudgeEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NudgeStore

    let existingRule: NudgeRule?
    let onPreview: (NudgeRule) -> Void

    @State private var appName: String
    @State private var categoryLabel: String
    @State private var iconSystemName: String
    @State private var iconStyle: NudgeIconStyle
    @State private var message: String
    @State private var isEnabled: Bool
    @State private var holdToUnlock: Bool

    @State private var isFamilyPickerPresented = false
    @State private var showDeleteConfirmation = false

    private let maxMessageLength = 120

    init(store: NudgeStore, rule: NudgeRule?, onPreview: @escaping (NudgeRule) -> Void) {
        self.store = store
        self.existingRule = rule
        self.onPreview = onPreview
        _appName = State(initialValue: rule?.appName ?? "")
        _categoryLabel = State(initialValue: rule?.categoryLabel ?? "App")
        _iconSystemName = State(initialValue: rule?.iconSystemName ?? "bell.badge")
        _iconStyle = State(initialValue: rule?.iconStyle ?? .indigo)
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

                    messageField

                    VStack(alignment: .leading, spacing: 16) {
                        Toggle("Active", isOn: $isEnabled)
                        Toggle("Pause before opening", isOn: $holdToUnlock)
                    }
                    .font(.system(size: 15))
                    .tint(SereneColor.primary)

                    VStack(alignment: .leading, spacing: 14) {
                        Button("Choose apps") {
                            isFamilyPickerPresented = true
                        }

                        Button("Preview") {
                            let draft = makeRule()
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                onPreview(draft)
                            }
                        }

                        if existingRule != nil {
                            Button("Delete", role: .destructive) {
                                showDeleteConfirmation = true
                            }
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
            .familyActivityPicker(isPresented: $isFamilyPickerPresented, selection: $store.selection)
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

    private var messageField: some View {
        ZStack(alignment: .topLeading) {
            if message.isEmpty {
                Text("Reminder")
                    .font(.system(size: 16))
                    .foregroundColor(SereneColor.outline)
                    .padding(.top, 8)
                    .padding(.leading, 4)
            }

            TextEditor(text: $message)
                .font(.system(size: 16))
                .foregroundColor(SereneColor.onSurface)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 120)
                .onChange(of: message) { updated in
                    if updated.count > maxMessageLength {
                        message = String(updated.prefix(maxMessageLength))
                    }
                }
        }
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
