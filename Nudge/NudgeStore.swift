import FamilyControls
import Foundation
import ManagedSettings
import SwiftUI

@MainActor
final class NudgeStore: ObservableObject {
    @Published var rules: [NudgeRule] {
        didSet { saveRules() }
    }
    @Published var interventions: [InterventionEntry] {
        didSet { saveInterventions() }
    }
    @Published var selection = FamilyActivitySelection()
    @Published var authorizationStatusText = "Not authorized"
    @Published var isAuthorized = false
    @Published var lastStatusDetail: String?

    private let rulesKey = "nudge.rules.v1"
    private let interventionsKey = "nudge.interventions.v1"
    private let store = ManagedSettingsStore()

    init() {
        if let data = UserDefaults.standard.data(forKey: rulesKey),
           let decoded = try? JSONDecoder().decode([NudgeRule].self, from: data),
           !decoded.isEmpty {
            self.rules = decoded
        } else {
            self.rules = NudgeRule.starterRules
        }

        if let logData = UserDefaults.standard.data(forKey: interventionsKey),
           let decodedLogs = try? JSONDecoder().decode([InterventionEntry].self, from: logData) {
            self.interventions = decodedLogs
        } else {
            self.interventions = [
                InterventionEntry(
                    id: UUID(),
                    appName: "Instagram & TikTok",
                    message: "Remember to turn off Save Video before posting.",
                    outcome: "Paused",
                    timestamp: Date().addingTimeInterval(-1800)
                ),
                InterventionEntry(
                    id: UUID(),
                    appName: "X (formerly Twitter)",
                    message: "Notice your heart rate. Set an intention before reading replies.",
                    outcome: "Mindful entry",
                    timestamp: Date().addingTimeInterval(-5400)
                )
            ]
        }

        refreshAuthorizationStatus()
    }

    var activeRulesCount: Int {
        rules.filter { $0.isEnabled }.count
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
    }

    func applyShieldSelection() {
        guard isAuthorized else { return }
        if activeRulesCount > 0 && !selection.applicationTokens.isEmpty {
            store.shield.applications = selection.applicationTokens
        } else {
            store.shield.applications = nil
        }
    }

    func toggleRule(_ rule: NudgeRule) {
        guard let index = rules.firstIndex(where: { $0.id == rule.id }) else { return }
        rules[index].isEnabled.toggle()
        applyShieldSelection()
    }

    func upsertRule(_ rule: NudgeRule) {
        if let index = rules.firstIndex(where: { $0.id == rule.id }) {
            rules[index] = rule
        } else {
            rules.insert(rule, at: 0)
        }
        applyShieldSelection()
    }

    func deleteRule(_ rule: NudgeRule) {
        rules.removeAll { $0.id == rule.id }
        applyShieldSelection()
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

    func resetDefaults() {
        rules = NudgeRule.starterRules
        applyShieldSelection()
    }

    private func saveRules() {
        if let data = try? JSONEncoder().encode(rules) {
            UserDefaults.standard.set(data, forKey: rulesKey)
        }
    }

    private func saveInterventions() {
        if let data = try? JSONEncoder().encode(interventions) {
            UserDefaults.standard.set(data, forKey: interventionsKey)
        }
    }
}
