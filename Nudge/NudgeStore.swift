import FamilyControls
import Foundation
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
    #if targetEnvironment(simulator)
    /// Dummy app names chosen in the Simulator-only picker. The real
    /// `FamilyActivitySelection` cannot be populated there, because its tokens only
    /// come from a picker that can enumerate installed apps.
    @Published var simulatorSelection: Set<String> = [] {
        didSet { saveSimulatorSelection() }
    }
    #endif
    @Published var authorizationStatusText = "Not authorized"
    @Published var isAuthorized = false
    @Published var lastStatusDetail: String?

    private let activityService: ActivityMonitoringService

    init() {
        #if targetEnvironment(simulator)
        self.activityService = SimulatorActivityMonitoringService()
        #else
        self.activityService = SystemActivityMonitoringService()
        #endif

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

        #if targetEnvironment(simulator)
        if let simData = defaults.data(forKey: SharedConfig.simulatorSelectionKey),
           let decodedApps = try? JSONDecoder().decode(Set<String>.self, from: simData) {
            self.simulatorSelection = decodedApps
        }
        #endif

        refreshAuthorizationStatus()
        applyShieldSelection()
        updateShieldContent()
    }

    var activeRulesCount: Int {
        rules.filter { $0.isEnabled }.count
    }

    var selectedCount: Int {
        let tokenCount = selection.applicationTokens.count
            + selection.categoryTokens.count
            + selection.webDomainTokens.count

        #if targetEnvironment(simulator)
        return tokenCount + simulatorSelection.count
        #else
        return tokenCount
        #endif
    }

    var todayInterventionCount: Int {
        let calendar = Calendar.current
        return interventions.filter { calendar.isDateInToday($0.timestamp) }.count
    }

    var estimatedMinutesSaved: Int {
        todayInterventionCount * 3
    }

    func refreshAuthorizationStatus() {
        switch activityService.authorizationState {
        case .approved:
            isAuthorized = true
            authorizationStatusText = "Active"
        case .denied:
            isAuthorized = false
            authorizationStatusText = "Denied"
        case .notDetermined:
            isAuthorized = false
            authorizationStatusText = "Not authorized"
        case .unavailable:
            isAuthorized = false
            authorizationStatusText = "Unavailable"
        }
    }

    func requestAuthorization() async {
        do {
            try await activityService.requestAuthorization()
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

        activityService.applyShield(selection: selection, shieldActive: active)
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

    /// Invoked by the Simulator seeder's threshold handler. Uses the matching nudge
    /// when one exists so the logged entry carries that rule's message.
    func recordUsageThreshold(_ event: UsageThresholdEvent) {
        if let rule = rules.first(where: {
            $0.isEnabled && $0.appName.caseInsensitiveCompare(event.appName) == .orderedSame
        }) {
            recordIntervention(for: rule, outcome: "Threshold reached")
            return
        }

        let limitLabel = event.thresholdSeconds >= 60
            ? "\(Int((event.thresholdSeconds / 60).rounded())) minute limit"
            : "\(Int(event.thresholdSeconds.rounded())) second limit"

        interventions.insert(
            InterventionEntry(
                id: UUID(),
                appName: event.appName,
                message: "You've hit your \(limitLabel) for \(event.appName).",
                outcome: "Threshold reached",
                timestamp: event.reachedAt
            ),
            at: 0
        )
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

    #if targetEnvironment(simulator)
    private func saveSimulatorSelection() {
        if let data = try? JSONEncoder().encode(simulatorSelection) {
            SharedConfig.defaults.set(data, forKey: SharedConfig.simulatorSelectionKey)
        }
    }
    #endif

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
