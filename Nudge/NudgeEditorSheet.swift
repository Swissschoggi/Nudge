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
    @State private var cooldown: CooldownPeriod
    @State private var hapticEnabled: Bool
    @State private var holdToUnlock: Bool

    @State private var isAppChooserPresented = false
    @State private var isFamilyPickerPresented = false
    @State private var showDeleteConfirmation = false

    private let maxMessageLength = 120

    init(store: NudgeStore, rule: NudgeRule?) {
        self.store = store
        self.existingRule = rule
        let preset = NudgeAppPreset.presets[0]
        _appName = State(initialValue: rule?.appName ?? preset.name)
        _categoryLabel = State(initialValue: rule?.categoryLabel ?? preset.category)
        _iconSystemName = State(initialValue: rule?.iconSystemName ?? preset.iconSystemName)
        _iconStyle = State(initialValue: rule?.iconStyle ?? preset.iconStyle)
        _message = State(initialValue: rule?.message ?? "Remember to turn off Save Video before posting.")
        _isEnabled = State(initialValue: rule?.isEnabled ?? true)
        _cooldown = State(initialValue: rule?.cooldown ?? .fifteenMinutes)
        _hapticEnabled = State(initialValue: rule?.hapticEnabled ?? true)
        _holdToUnlock = State(initialValue: rule?.holdToUnlock ?? false)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    previewSection
                    targetApplicationSection
                    messageSection
                    behaviorSection
                    guardIntensitySection
                    if existingRule != nil {
                        deleteSection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
            }
            .background(SereneColor.surfaceLow.ignoresSafeArea())
            .navigationTitle(existingRule == nil ? "Create Nudge" : "Edit Nudge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(SereneColor.primary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveRule()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(SereneColor.primary)
                }
            }
            .sheet(isPresented: $isAppChooserPresented) {
                targetPresetSheet
            }
            .familyActivityPicker(isPresented: $isFamilyPickerPresented, selection: $store.selection)
            .alert("Delete this nudge?", isPresented: $showDeleteConfirmation) {
                Button("Delete Nudge", role: .destructive) {
                    if let existingRule = existingRule {
                        store.deleteRule(existingRule)
                    }
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Deleting removes this shield prompt immediately across all associated launch triggers.")
            }
        }
    }

    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionOverline("Interactive Preview")

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.white.opacity(0.14))
                            .frame(width: 28, height: 28)
                        Image(systemName: "bell.badge.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: 0xE1E0FF))
                    }

                    VStack(alignment: .leading, spacing: 1) {
                        Text("\(appName.uppercased()) SHIELD")
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(0.5)
                            .foregroundColor(Color(hex: 0xE1E0FF))
                        Text(isEnabled ? "Intervention Active" : "Intervention Paused")
                            .font(.system(size: 11))
                            .foregroundColor(Color.white.opacity(0.68))
                    }

                    Spacer()
                }

                Text(trimmedPreviewMessage)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)

                HStack {
                    Label(
                        hapticEnabled ? "Soft Haptic" : "Silent",
                        systemImage: hapticEnabled ? "iphone.radiowaves.left.and.right" : "speaker.slash"
                    )
                    .font(.system(size: 11))
                    .foregroundColor(Color.white.opacity(0.62))

                    Spacer()

                    Text("Dismiss")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(Color(hex: 0xE1E0FF))
                }
                .padding(.top, 4)
            }
            .padding(16)
            .background(
                LinearGradient(
                    colors: [Color(hex: 0x213145), Color(hex: 0x0B1C30)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: Color(hex: 0x0B1C30).opacity(0.16), radius: 12, x: 0, y: 6)
        }
    }

    private var targetApplicationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionOverline("Target Application")

            Button {
                isAppChooserPresented = true
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.clear)
                            .background(iconStyle.backgroundView)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .frame(width: 44, height: 44)
                        Image(systemName: iconSystemName)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(iconStyle.foregroundColor)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Text(appName)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(SereneColor.onSurface)
                                .lineLimit(1)

                            Text(isEnabled ? "Shielded" : "Paused")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(SereneColor.onSurfaceVariant)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(SereneColor.surfaceContainer))
                        }

                        Text(categoryLabel)
                            .font(.system(size: 13))
                            .foregroundColor(SereneColor.onSurfaceVariant)
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        Text("Change")
                            .font(.system(size: 14))
                            .foregroundColor(SereneColor.onSurfaceVariant)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(SereneColor.outline)
                    }
                }
                .padding(14)
                .sereneCard(cornerRadius: 20)
            }
            .buttonStyle(.plain)
        }
    }

    private var messageSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                sectionOverline("Nudge Message")
                Spacer()
                Text("\(message.count)/\(maxMessageLength)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(SereneColor.onSurfaceVariant)
            }

            VStack(alignment: .leading, spacing: 12) {
                ZStack(alignment: .topLeading) {
                    if message.isEmpty {
                        Text("What would you like to remind yourself before opening?")
                            .font(.system(size: 15))
                            .foregroundColor(SereneColor.outline)
                            .padding(.top, 8)
                            .padding(.leading, 4)
                    }

                    TextEditor(text: $message)
                        .font(.system(size: 15))
                        .foregroundColor(SereneColor.onSurface)
                        .frame(minHeight: 74)
                        .scrollContentBackground(.hidden)
                        .onChange(of: message) { updated in
                            if updated.count > maxMessageLength {
                                message = String(updated.prefix(maxMessageLength))
                            }
                        }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Quick suggestions")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(SereneColor.onSurfaceVariant)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(NudgeRule.messageSuggestions, id: \.label) { suggestion in
                                Button {
                                    message = String(suggestion.text.prefix(maxMessageLength))
                                } label: {
                                    Text(suggestion.label)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(SereneColor.primary)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .background(Capsule().fill(SereneColor.surfaceLow))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(14)
            .sereneCard(cornerRadius: 20)
        }
    }

    private var behaviorSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionOverline("Behavior & Triggers")

            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    badgeIcon("switch.2", background: SereneColor.primaryFixed, foreground: SereneColor.primary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Enable Nudge")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(SereneColor.onSurface)
                        Text("Activate shield on app open")
                            .font(.system(size: 12))
                            .foregroundColor(SereneColor.onSurfaceVariant)
                    }
                    Spacer()
                    Toggle("", isOn: $isEnabled)
                        .labelsHidden()
                        .tint(SereneColor.primary)
                }
                .padding(14)

                Divider().padding(.leading, 58)

                HStack(spacing: 12) {
                    badgeIcon("clock", background: SereneColor.secondaryFixed, foreground: SereneColor.secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Cooldown Period")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(SereneColor.onSurface)
                        Text("Prevent repeat prompts")
                            .font(.system(size: 12))
                            .foregroundColor(SereneColor.onSurfaceVariant)
                    }
                    Spacer()
                    Picker("Cooldown", selection: $cooldown) {
                        ForEach(CooldownPeriod.allCases) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(SereneColor.onSurfaceVariant)
                }
                .padding(14)

                Divider().padding(.leading, 58)

                HStack(spacing: 12) {
                    badgeIcon("iphone.radiowaves.left.and.right", background: SereneColor.tertiaryFixed, foreground: SereneColor.tertiary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Haptic Feedback")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(SereneColor.onSurface)
                        Text("Soft sensory tap on display")
                            .font(.system(size: 12))
                            .foregroundColor(SereneColor.onSurfaceVariant)
                    }
                    Spacer()
                    Toggle("", isOn: $hapticEnabled)
                        .labelsHidden()
                        .tint(SereneColor.primary)
                }
                .padding(14)
            }
            .sereneCard(cornerRadius: 20)
        }
    }

    private var guardIntensitySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionOverline("Guard Intensity")

            HStack(spacing: 12) {
                badgeIcon("lock.badge.clock", background: SereneColor.surfaceHigh, foreground: SereneColor.primary)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Hold-to-Unlock Delay")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(SereneColor.onSurface)
                    Text("Requires 3s press before entry")
                        .font(.system(size: 12))
                        .foregroundColor(SereneColor.onSurfaceVariant)
                }
                Spacer()
                Toggle("", isOn: $holdToUnlock)
                    .labelsHidden()
                    .tint(SereneColor.primary)
            }
            .padding(14)
            .sereneCard(cornerRadius: 20)
        }
    }

    private var deleteSection: some View {
        VStack(spacing: 8) {
            Button(role: .destructive) {
                showDeleteConfirmation = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "trash")
                    Text("Delete Nudge")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(SereneColor.error)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .sereneCard(cornerRadius: 20)
            }
            .buttonStyle(.plain)

            Text("Deleting removes this shield prompt immediately across all associated launch triggers.")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(SereneColor.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
        }
        .padding(.top, 4)
    }

    private var targetPresetSheet: some View {
        TargetAppChooserSheet(
            appName: $appName,
            categoryLabel: $categoryLabel,
            iconSystemName: $iconSystemName,
            iconStyle: $iconStyle,
            onOpenFamilyPicker: {
                isFamilyPickerPresented = true
            }
        )
        .presentationDetents([.medium, .large])
    }

    private var trimmedPreviewMessage: String {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Enter your nudge message below..." : trimmed
    }

    private func sectionOverline(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.system(size: 11, weight: .semibold))
            .tracking(0.6)
            .foregroundColor(SereneColor.onSurfaceVariant)
            .padding(.horizontal, 4)
    }

    private func badgeIcon(_ systemName: String, background: Color, foreground: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(background)
                .frame(width: 32, height: 32)
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(foreground)
        }
    }

    private func saveRule() {
        let cleanName = appName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        let updatedRule = NudgeRule(
            id: existingRule?.id ?? UUID(),
            appName: cleanName.isEmpty ? "Selected App" : cleanName,
            categoryLabel: categoryLabel,
            iconSystemName: iconSystemName,
            iconStyle: iconStyle,
            message: cleanMessage.isEmpty ? "Take a calm breath before continuing." : cleanMessage,
            isEnabled: isEnabled,
            cooldown: cooldown,
            hapticEnabled: hapticEnabled,
            holdToUnlock: holdToUnlock
        )
        store.upsertRule(updatedRule)
        dismiss()
    }
}

private struct TargetAppChooserSheet: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var appName: String
    @Binding var categoryLabel: String
    @Binding var iconSystemName: String
    @Binding var iconStyle: NudgeIconStyle

    let onOpenFamilyPicker: () -> Void

    var body: some View {
        NavigationStack {
            List {
                presetsSection
                customNameSection
                familyPickerSection
            }
            .navigationTitle("Target Application")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var presetsSection: some View {
        Section("App Presets") {
            ForEach(NudgeAppPreset.presets) { preset in
                presetRow(preset)
            }
        }
    }

    private var customNameSection: some View {
        Section("Custom App Name") {
            TextField("App or group name", text: $appName)
        }
    }

    private var familyPickerSection: some View {
        Section("Screen Time Picker (Physical Device)") {
            Button {
                dismiss()
                onOpenFamilyPicker()
            } label: {
                Label("Choose from Installed Apps", systemImage: "apps.iphone")
                    .foregroundColor(SereneColor.primary)
            }
        }
    }

    private func presetRow(_ preset: NudgeAppPreset) -> some View {
        Button {
            appName = preset.name
            categoryLabel = preset.category
            iconSystemName = preset.iconSystemName
            iconStyle = preset.iconStyle
            dismiss()
        } label: {
            HStack(spacing: 12) {
                presetIcon(preset)
                VStack(alignment: .leading, spacing: 2) {
                    Text(preset.name)
                        .foregroundColor(SereneColor.onSurface)
                    Text(preset.category)
                        .font(.caption)
                        .foregroundColor(SereneColor.onSurfaceVariant)
                }
                Spacer()
                if appName == preset.name {
                    Image(systemName: "checkmark")
                        .foregroundColor(SereneColor.primary)
                }
            }
        }
    }

    private func presetIcon(_ preset: NudgeAppPreset) -> some View {
        ZStack {
            preset.iconStyle.backgroundView
                .frame(width: 34, height: 34)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            Image(systemName: preset.iconSystemName)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(preset.iconStyle.foregroundColor)
        }
    }
}
