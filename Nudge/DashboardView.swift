import FamilyControls
import SwiftUI

struct DashboardView: View {
    @StateObject private var store = NudgeStore()

    @State private var selectedTab = 0
    @State private var isFamilyPickerPresented = false
    @State private var isCreatingNewRule = false
    @State private var editingRule: NudgeRule?
    @State private var previewingRule: NudgeRule?

    var body: some View {
        TabView(selection: $selectedTab) {
            nudgesTab
                .tabItem {
                    Label("Nudges", systemImage: "bolt")
                }
                .tag(0)

            timelineTab
                .tabItem {
                    Label("Timeline", systemImage: "clock")
                }
                .tag(1)

            insightsTab
                .tabItem {
                    Label("Insights", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)

            preferencesTab
                .tabItem {
                    Label("Preferences", systemImage: "slider.horizontal.3")
                }
                .tag(3)
        }
        .tint(SereneColor.primary)
        .sheet(isPresented: $isCreatingNewRule) {
            NudgeEditorSheet(store: store, rule: nil)
        }
        .sheet(item: $editingRule) { rule in
            NudgeEditorSheet(store: store, rule: rule)
        }
        .fullScreenCover(item: $previewingRule) { rule in
            ShieldPreviewView(rule: rule) { outcome in
                store.recordIntervention(for: rule, outcome: outcome)
            }
        }
        .familyActivityPicker(isPresented: $isFamilyPickerPresented, selection: $store.selection)
        .onChange(of: store.selection) { _ in
            store.applyShieldSelection()
        }
    }

    private var nudgesTab: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    subHeaderBanner
                    screenTimeShieldCard
                    activeNudgesSection
                    addNewNudgeButton
                    summaryCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(SereneColor.surface.ignoresSafeArea())
            .navigationTitle("Nudges")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isCreatingNewRule = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(SereneColor.primary)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(SereneColor.surfaceHigh))
                    }
                    .accessibilityLabel("Add new nudge")
                }
            }
        }
    }

    private var subHeaderBanner: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(SereneColor.primaryFixed)
                        .frame(width: 24, height: 24)
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(SereneColor.primary)
                }

                Text("Gentle Guard")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(SereneColor.onSurface)
            }

            Text("A mindful breath & reminder before you launch an app.")
                .font(.system(size: 14))
                .foregroundColor(SereneColor.onSurfaceVariant)
        }
    }

    private var screenTimeShieldCard: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(SereneColor.tertiaryFixed)
                    .frame(width: 42, height: 42)
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 20))
                    .foregroundColor(SereneColor.onTertiaryFixed)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Screen Time Shield")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(SereneColor.onSurface)

                    Spacer()

                    HStack(spacing: 5) {
                        Circle()
                            .fill(store.isAuthorized ? SereneColor.primary : SereneColor.secondaryContainer)
                            .frame(width: 6, height: 6)
                        Text(store.authorizationStatusText)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(
                                store.isAuthorized
                                    ? SereneColor.onPrimaryFixedVariant
                                    : SereneColor.onSecondaryFixedVariant
                            )
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(
                        Capsule().fill(
                            store.isAuthorized ? SereneColor.primaryFixed : SereneColor.secondaryFixed
                        )
                    )
                }

                Text("Powered by Apple Family Controls to intervene softly before opening habitual apps.")
                    .font(.system(size: 13))
                    .foregroundColor(SereneColor.onSurfaceVariant)
                    .fixedSize(horizontal: false, vertical: true)

                if let detail = store.lastStatusDetail {
                    Text(detail)
                        .font(.system(size: 12))
                        .foregroundColor(SereneColor.onSurfaceVariant)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(SereneColor.surfaceLow)
                        )
                }

                HStack(spacing: 10) {
                    if !store.isAuthorized {
                        Button {
                            Task {
                                await store.requestAuthorization()
                            }
                        } label: {
                            Label("Enable Screen Time", systemImage: "shield.lefthalf.filled")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(SereneColor.primary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(SereneColor.surfaceHigh))
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        isFamilyPickerPresented = true
                    } label: {
                        Label(
                            store.selection.applicationTokens.isEmpty
                                ? "Choose Apps to Nudge"
                                : "Apps (\(store.selection.applicationTokens.count))",
                            systemImage: "app.badge"
                        )
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(SereneColor.primary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(SereneColor.surfaceHigh))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 2)
            }
        }
        .padding(16)
        .sereneCard(cornerRadius: 22)
    }

    private var activeNudgesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 8) {
                    Text("Active Nudges")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(SereneColor.onSurface)

                    Text("\(store.activeRulesCount) Active")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(SereneColor.primary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(SereneColor.surfaceContainer))
                }

                Spacer()

                if let sampleRule = store.rules.first(where: { $0.isEnabled }) ?? store.rules.first {
                    Button {
                        previewingRule = sampleRule
                    } label: {
                        HStack(spacing: 3) {
                            Text("Preview")
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(SereneColor.primary)
                    }
                }
            }
            .padding(.horizontal, 2)

            VStack(spacing: 0) {
                ForEach(Array(store.rules.enumerated()), id: \.element.id) { index, rule in
                    nudgeRow(rule: rule)

                    if index < store.rules.count - 1 {
                        Divider().padding(.leading, 68)
                    }
                }
            }
            .sereneCard(cornerRadius: 22)
        }
    }

    private func nudgeRow(rule: NudgeRule) -> some View {
        HStack(spacing: 12) {
            Button {
                editingRule = rule
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.clear)
                            .background(rule.iconStyle.backgroundView)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .frame(width: 44, height: 44)
                        Image(systemName: rule.iconSystemName)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(rule.iconStyle.foregroundColor)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text(rule.appName)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(SereneColor.onSurface)
                                .lineLimit(1)

                            Text(rule.isEnabled ? rule.categoryLabel : "Paused")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(SereneColor.onSurfaceVariant)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(
                                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                                        .fill(SereneColor.surfaceContainer)
                                )
                        }

                        Text("“\(rule.message)”")
                            .font(.system(size: 13))
                            .foregroundColor(SereneColor.onSurfaceVariant)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer(minLength: 4)
                }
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
        .padding(14)
        .opacity(rule.isEnabled ? 1.0 : 0.68)
    }

    private var addNewNudgeButton: some View {
        Button {
            isCreatingNewRule = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle")
                    .font(.system(size: 18, weight: .semibold))
                Text("Add New Nudge")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(SereneColor.primary)
            )
        }
        .buttonStyle(.plain)
    }

    private var summaryCard: some View {
        Button {
            selectedTab = 2
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(SereneColor.surfaceHigh)
                        .frame(width: 38, height: 38)
                    Image(systemName: "wind")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(SereneColor.primary)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(store.todayInterventionCount) Interventions Today")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(SereneColor.onSurface)
                    Text("Saved an estimated \(store.estimatedMinutesSaved) mins of mindless scrolling")
                        .font(.system(size: 13))
                        .foregroundColor(SereneColor.onSurfaceVariant)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(SereneColor.outlineVariant)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(SereneColor.surfaceLow)
            )
        }
        .buttonStyle(.plain)
    }

    private var timelineTab: some View {
        NavigationStack {
            List {
                if store.interventions.isEmpty {
                    Text("No interventions recorded yet. Try Preview on the Nudges tab.")
                        .foregroundColor(SereneColor.onSurfaceVariant)
                } else {
                    ForEach(store.interventions) { entry in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(entry.appName)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(SereneColor.onSurface)
                                Spacer()
                                Text(entry.outcome)
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(SereneColor.primary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Capsule().fill(SereneColor.primaryFixed))
                            }
                            Text("“\(entry.message)”")
                                .font(.system(size: 13))
                                .foregroundColor(SereneColor.onSurfaceVariant)
                            Text(entry.timestamp, style: .relative)
                                .font(.system(size: 11))
                                .foregroundColor(SereneColor.outline)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Timeline")
        }
    }

    private var insightsTab: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 12) {
                        insightMetricCard(
                            title: "Today's Nudges",
                            value: "\(store.todayInterventionCount)",
                            icon: "bell.badge.fill",
                            tint: SereneColor.primary
                        )
                        insightMetricCard(
                            title: "Est. Time Saved",
                            value: "\(store.estimatedMinutesSaved)m",
                            icon: "hourglass",
                            tint: SereneColor.tertiary
                        )
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Active Rules")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(SereneColor.onSurface)
                        Text("\(store.activeRulesCount) of \(store.rules.count) app nudges are currently armed.")
                            .font(.system(size: 13))
                            .foregroundColor(SereneColor.onSurfaceVariant)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .sereneCard(cornerRadius: 20)
                }
                .padding(16)
            }
            .background(SereneColor.surface.ignoresSafeArea())
            .navigationTitle("Insights")
        }
    }

    private func insightMetricCard(title: String, value: String, icon: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(tint)
            Text(value)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(SereneColor.onSurface)
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(SereneColor.onSurfaceVariant)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .sereneCard(cornerRadius: 20)
    }

    private var preferencesTab: some View {
        NavigationStack {
            Form {
                Section("Screen Time") {
                    LabeledContent("Authorization", value: store.authorizationStatusText)
                    Button("Refresh Status") {
                        store.refreshAuthorizationStatus()
                    }
                }

                Section("Test Shield Overlay") {
                    ForEach(store.rules) { rule in
                        Button("Preview \(rule.appName)") {
                            previewingRule = rule
                        }
                    }
                }

                Section("Data") {
                    Button("Reset Starter Nudges") {
                        store.resetDefaults()
                    }
                    .foregroundColor(SereneColor.error)
                }
            }
            .navigationTitle("Preferences")
        }
    }
}
