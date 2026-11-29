import Foundation
import SwiftUI

enum CooldownPeriod: String, CaseIterable, Codable, Identifiable {
    case always = "Every launch"
    case fifteenMinutes = "Every 15 mins"
    case thirtyMinutes = "Every 30 mins"
    case oneHour = "Every hour"

    var id: String { rawValue }
}

enum NudgeIconStyle: String, CaseIterable, Codable {
    case sunrise
    case midnight
    case indigo
    case amber
    case sky

    @ViewBuilder
    var backgroundView: some View {
        switch self {
        case .sunrise:
            LinearGradient(
                colors: [
                    Color(hex: 0xFEA619),
                    Color(hex: 0xFFDAD6),
                    Color(hex: 0xE1E0FF)
                ],
                startPoint: .bottomLeading,
                endPoint: .topTrailing
            )
        case .midnight:
            SereneColor.onSurface
        case .indigo:
            SereneColor.primaryFixed
        case .amber:
            SereneColor.secondaryFixed
        case .sky:
            SereneColor.tertiaryFixed
        }
    }

    var foregroundColor: Color {
        switch self {
        case .sunrise:
            return Color(hex: 0x0B1C30)
        case .midnight:
            return .white
        case .indigo:
            return SereneColor.primary
        case .amber:
            return SereneColor.onSecondaryFixedVariant
        case .sky:
            return SereneColor.onTertiaryFixed
        }
    }
}

struct NudgeAppPreset: Identifiable, Hashable {
    let id: String
    let name: String
    let category: String
    let iconSystemName: String
    let iconStyle: NudgeIconStyle

    static let presets: [NudgeAppPreset] = [
        NudgeAppPreset(
            id: "instagram",
            name: "Instagram & TikTok",
            category: "Media",
            iconSystemName: "camera",
            iconStyle: .sunrise
        ),
        NudgeAppPreset(
            id: "x",
            name: "X (formerly Twitter)",
            category: "News",
            iconSystemName: "bird",
            iconStyle: .midnight
        ),
        NudgeAppPreset(
            id: "mail",
            name: "Mail & Work Email",
            category: "Work",
            iconSystemName: "envelope",
            iconStyle: .indigo
        ),
        NudgeAppPreset(
            id: "reddit",
            name: "Reddit",
            category: "Forum",
            iconSystemName: "bubble.left.and.bubble.right",
            iconStyle: .amber
        ),
        NudgeAppPreset(
            id: "youtube",
            name: "YouTube & Shorts",
            category: "Video",
            iconSystemName: "play.rectangle",
            iconStyle: .sky
        )
    ]
}

struct NudgeRule: Identifiable, Codable, Equatable {
    var id: UUID
    var appName: String
    var categoryLabel: String
    var iconSystemName: String
    var iconStyle: NudgeIconStyle
    var message: String
    var isEnabled: Bool
    var cooldown: CooldownPeriod
    var hapticEnabled: Bool
    var holdToUnlock: Bool

    static let messageSuggestions: [(label: String, text: String)] = [
        ("Deep breath check", "Take 3 intentional breaths before you continue."),
        ("Intentional check-in", "What was your main goal for opening this?"),
        ("Turn off Save Video", "Remember to turn off Save Video before posting."),
        ("Set 5m limit", "Set a mental 5-minute timer before scrolling.")
    ]

    static let starterRules: [NudgeRule] = [
        NudgeRule(
            id: UUID(),
            appName: "Instagram & TikTok",
            categoryLabel: "Media",
            iconSystemName: "camera",
            iconStyle: .sunrise,
            message: "Remember to turn off Save Video before posting.",
            isEnabled: true,
            cooldown: .fifteenMinutes,
            hapticEnabled: true,
            holdToUnlock: false
        ),
        NudgeRule(
            id: UUID(),
            appName: "X (formerly Twitter)",
            categoryLabel: "News",
            iconSystemName: "bird",
            iconStyle: .midnight,
            message: "Notice your heart rate. Set an intention before reading replies.",
            isEnabled: true,
            cooldown: .thirtyMinutes,
            hapticEnabled: true,
            holdToUnlock: false
        ),
        NudgeRule(
            id: UUID(),
            appName: "Mail & Work Email",
            categoryLabel: "Work",
            iconSystemName: "envelope",
            iconStyle: .indigo,
            message: "Is this urgent, or can it wait until your scheduled 3:00 PM inbox sweep?",
            isEnabled: true,
            cooldown: .oneHour,
            hapticEnabled: false,
            holdToUnlock: false
        ),
        NudgeRule(
            id: UUID(),
            appName: "Reddit",
            categoryLabel: "Forum",
            iconSystemName: "bubble.left.and.bubble.right",
            iconStyle: .amber,
            message: "Set a mental 5-minute timer before diving into the rabbit hole.",
            isEnabled: false,
            cooldown: .fifteenMinutes,
            hapticEnabled: true,
            holdToUnlock: true
        )
    ]
}

struct InterventionEntry: Identifiable, Codable {
    var id: UUID
    var appName: String
    var message: String
    var outcome: String
    var timestamp: Date
}
