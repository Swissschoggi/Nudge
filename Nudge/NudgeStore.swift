import FamilyControls
import Foundation
import ManagedSettings
import SwiftUI

@MainActor
final class NudgeStore: ObservableObject {
    @Published var rules: [NudgeRule] {
        didSet {
            saveRules()
            applyShieldSelection()
            updateShieldContent()
        }
    }
    @Published var interventions: [InterventionEntry] {
        didSet { saveInterventions() }
    }
    @Published var selection = FamilyActivitySelection() {
        didSet {
            saveSelection()
            applyShieldSelection()
        }
    }
    @Published var authorizationStatusText = "Not authorized"
    @Published var isAuthorized = false
    @Published var lastStatusDetail: String?

    private let store = ManagedSettingsStore()

    init() {
        let defaults = SharedConfig.defaults

        if let data = defaults.data(forKey: SharedConfig.rulesKey),
           let decoded = try? JSONDecoder().decode([NudgeRule].self, from: data) {
            self.rules = decoded
        } else {
            self.rules = []
        }

        if let logData = defaults.data(forKey: SharedConfig.interventionsKey),
           let decodedLogs = try? JSONDecoder().decode([InterventionEntry].self, from: logData) {
            self.interventions = decodedLogs
        } else {
            self.interventions = []
        }

        if let selectionData = defaults.data(forKey: SharedConfig.selectionKey),
           let decodedSelection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: selectionData) {
            self.selection = decodedSelection
        }

        refreshAuthorizationStatus()
        applyShieldSelection()
        updateShieldContent()
    }

    var activeRulesCount: Int {
        rules.filter { $0.isEnabled }.count
    }

    var selectedCount: Int {
        selection.applicationTokens.count
            + selection.categoryTokens.count
            + selection.webDomainTokens.count
    }

    var todayInterventionCount: Int {
        let calendar = Calendar.current
        return interventions.filter { calendar.isDateInToday($0.timestamp) }.count
    }

    var estimatedMinutesSaved: Int {
        todayInterventionCount * 3
    }

    func refreshAuthorizationStatus() {
        switch AuthorizationCenter.shared.authorizationStatus {
        case .approved:
            isAuthorized = true
            authorizationStatusText = "Active"
        case .denied:
            isAuthorized = false
            authorizationStatusText = "Denied"
        case .notDetermined:
            isAuthorized = false
            authorizationStatusText = "Not authorized"
        @unknown default:
            isAuthorized = false
            authorizationStatusText = "Unavailable"
        }
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            refreshAuthorizationStatus()
            lastStatusDetail = nil
        } catch {
            refreshAuthorizationStatus()
            #if targetEnvironment(simulator)
            authorizationStatusText = "Simulator Mode"
            lastStatusDetail = "Family Controls requires a physical iPhone with a paid developer profile. You can still test the full UI and Shield Preview here."
            #else
            lastStatusDetail = error.localizedDescription
            #endif
        }
        applyShieldSelection()
    }

    func applyShieldSelection() {
        guard isAuthorized else { return }
        let active = activeRulesCount > 0 && selectedCount > 0

        store.shield.applications = active ? selection.applicationTokens : nil
        store.shield.applicationCategories =
            active && !selection.categoryTokens.isEmpty
                ? .specific(selection.categoryTokens)
                : nil
        store.shield.webDomains = active ? selection.webDomainTokens : nil
    }

    func toggleRule(_ rule: NudgeRule) {
        guard let index = rules.firstIndex(where: { $0.id == rule.id }) else { return }
        rules[index].isEnabled.toggle()
    }

    func upsertRule(_ rule: NudgeRule) {
        if let index = rules.firstIndex(where: { $0.id == rule.id }) {
            rules[index] = rule
        } else {
            rules.insert(rule, at: 0)
        }
    }

    func deleteRule(_ rule: NudgeRule) {
        rules.removeAll { $0.id == rule.id }
    }

    func recordIntervention(for rule: NudgeRule, outcome: String) {
        let entry = InterventionEntry(
            id: UUID(),
            appName: rule.appName,
            message: rule.message,
            outcome: outcome,
            timestamp: Date()
        )
        interventions.insert(entry, at: 0)
    }

    private func saveRules() {
        if let data = try? JSONEncoder().encode(rules) {
            SharedConfig.defaults.set(data, forKey: SharedConfig.rulesKey)
        }
    }

    private func saveInterventions() {
        if let data = try? JSONEncoder().encode(interventions) {
            SharedConfig.defaults.set(data, forKey: SharedConfig.interventionsKey)
        }
    }

    private func saveSelection() {
        if let data = try? JSONEncoder().encode(selection) {
            SharedConfig.defaults.set(data, forKey: SharedConfig.selectionKey)
        }
    }

    private func updateShieldContent() {
        let defaults = SharedConfig.defaults
        let active = rules
            .filter { $0.isEnabled }
            .map { SharedNudgeMessage(appName: $0.appName, message: $0.message) }

        if let data = try? JSONEncoder().encode(active) {
            defaults.set(data, forKey: SharedConfig.shieldMessagesKey)
        } else {
            defaults.removeObject(forKey: SharedConfig.shieldMessagesKey)
        }
    }
}
