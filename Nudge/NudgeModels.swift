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
}

struct InterventionEntry: Identifiable, Codable {
    var id: UUID
    var appName: String
    var message: String
    var outcome: String
    var timestamp: Date
}
