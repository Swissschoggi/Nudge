import Foundation

struct SharedNudgeMessage: Codable, Equatable {
    let appName: String
    let message: String
}

enum SharedConfig {
    static let appGroupIdentifier = "group.ch.gaechter.nudge"

    static let rulesKey = "nudge.rules.v1"
    static let interventionsKey = "nudge.interventions.v1"
    static let selectionKey = "nudge.selection.v1"
    static let shieldMessagesKey = "nudge.shield.messages.v1"

    /// Simulator Screen Time fixtures (also readable from the extensions).
    static let usageSessionsKey = "nudge.usage.sessions.v1"
    /// Dummy app names chosen in the Simulator-only app picker.
    static let simulatorSelectionKey = "nudge.simulator.selection.v1"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupIdentifier) ?? .standard
    }
}
