#if targetEnvironment(simulator)
import SwiftUI

/// Stand-in apps used wherever the Simulator cannot enumerate real applications.
struct SimulatorDummyApp: Identifiable, Hashable {
    let name: String
    let symbol: String
    let tint: Color
    /// Icon style a nudge rule should adopt when this app is its target.
    let style: NudgeIconStyle

    var id: String { name }

    static let all: [SimulatorDummyApp] = [
        SimulatorDummyApp(name: "Safari", symbol: "safari", tint: Color(hex: 0x0A84FF), style: .sky),
        SimulatorDummyApp(name: "YouTube", symbol: "play.rectangle.fill", tint: Color(hex: 0xFF3B30), style: .sunrise),
        SimulatorDummyApp(name: "Instagram", symbol: "camera.fill", tint: Color(hex: 0xC13584), style: .indigo),
        SimulatorDummyApp(name: "Messages", symbol: "message.fill", tint: Color(hex: 0x34C759), style: .amber),
        SimulatorDummyApp(name: "X", symbol: "at", tint: Color(hex: 0x1C1C1E), style: .midnight)
    ]

    static func named(_ name: String) -> SimulatorDummyApp? {
        all.first { $0.name == name }
    }
}

/// "2h 45m" / "45m" / "30s" — shared by every Simulator-only view.
func formatSimDuration(_ seconds: Double) -> String {
    let total = max(0, Int(seconds.rounded()))
    let hours = total / 3600
    let minutes = (total % 3600) / 60
    let remainder = total % 60

    if hours > 0 {
        return "\(hours)h \(minutes)m"
    }
    if minutes > 0 {
        return "\(minutes)m"
    }
    return "\(remainder)s"
}
#endif
