import FamilyControls
import SwiftUI

struct DashboardView: View {
    @StateObject private var store = NudgeStore()

    @State private var isFamilyPickerPresented = false
    @State private var isCreatingNewRule = false
    @State private var editingRule: NudgeRule?
    @State private var previewingRule: NudgeRule?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    statusRow

                    if store.rules.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("No nudges yet.")
                                .font(.system(size: 15))
                                .foregroundColor(SereneColor.onSurfaceVariant)

                            Button("Add one") {
                                isCreatingNewRule = true
                            }
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(SereneColor.primary)
                        }
                        .padding(.vertical, 24)
                    } else {
                        nudgeList
                    }

                    chooseAppsRow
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
                    Button {
                        isCreatingNewRule = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(SereneColor.onSurface)
                    }
                    .accessibilityLabel("Add nudge")
                }
            }
        }
        .tint(SereneColor.primary)
        .sheet(isPresented: $isCreatingNewRule) {
            NudgeEditorSheet(store: store, rule: nil) { previewRule in
                previewingRule = previewRule
            }
        }
        .sheet(item: $editingRule) { rule in
            NudgeEditorSheet(store: store, rule: rule) { previewRule in
                previewingRule = previewRule
            }
        }
        .fullScreenCover(item: $previewingRule) { rule in
            ShieldPreviewView(rule: rule) { outcome in
                store.recordIntervention(for: rule, outcome: outcome)
            }
        }
        .familyActivityPicker(isPresented: $isFamilyPickerPresented, selection: $store.selection)
    }

    @ViewBuilder
    private var statusRow: some View {
        if store.isAuthorized {
            HStack(spacing: 8) {
                Circle()
                    .fill(SereneColor.primary)
                    .frame(width: 6, height: 6)

                Text(
                    store.selection.applicationTokens.isEmpty
                        ? "Screen Time ready"
                        : "\(store.selection.applicationTokens.count) apps shielded"
                )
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
                    Text(
                        store.authorizationStatusText == "Simulator Mode"
                            ? "Preview mode"
                            : "Enable Screen Time"
                    )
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
        .opacity(rule.isEnabled ? 1.0 : 0.5)
        .contextMenu {
            Button {
                previewingRule = rule
            } label: {
                Label("Preview", systemImage: "eye")
            }

            Button(role: .destructive) {
                store.deleteRule(rule)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private var chooseAppsRow: some View {
        Button {
            isFamilyPickerPresented = true
        } label: {
            HStack {
                Text(
                    store.selection.applicationTokens.isEmpty
                        ? "Choose apps"
                        : "\(store.selection.applicationTokens.count) apps selected"
                )
                .font(.system(size: 14))
                .foregroundColor(SereneColor.onSurfaceVariant)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(SereneColor.outline)
            }
            .padding(.top, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
