import SwiftUI
import UIKit

enum SereneColor {
    static let surface = adaptive(light: 0xF8F9FF, dark: 0x090A0F)
    static let surfaceLowest = adaptive(light: 0xFFFFFF, dark: 0x131722)
    static let surfaceLow = adaptive(light: 0xEFF4FF, dark: 0x192030)
    static let surfaceContainer = adaptive(light: 0xE5EEFF, dark: 0x1E2738)
    static let surfaceHigh = adaptive(light: 0xDCE9FF, dark: 0x253044)
    static let surfaceHighest = adaptive(light: 0xD3E4FE, dark: 0x2D3A52)

    static let onSurface = adaptive(light: 0x0B1C30, dark: 0xF1F5FF)
    static let onSurfaceVariant = adaptive(light: 0x464554, dark: 0xA8B3C8)
    static let outline = adaptive(light: 0x767586, dark: 0x7D88A0)
    static let outlineVariant = adaptive(light: 0xC7C4D7, dark: 0x334155)

    static let primary = adaptive(light: 0x4648D4, dark: 0x7073FF)
    static let primaryContainer = adaptive(light: 0x6063EE, dark: 0x6063EE)
    static let primaryFixed = adaptive(light: 0xE1E0FF, dark: 0x26285E)
    static let onPrimaryFixedVariant = adaptive(light: 0x2F2EBE, dark: 0xC0C1FF)

    static let secondary = adaptive(light: 0x855300, dark: 0xFFB95F)
    static let secondaryContainer = adaptive(light: 0xFEA619, dark: 0xFEA619)
    static let secondaryFixed = adaptive(light: 0xFFDDB8, dark: 0x4A300A)
    static let onSecondaryFixedVariant = adaptive(light: 0x653E00, dark: 0xFFDDB8)

    static let tertiary = adaptive(light: 0x006577, dark: 0x4CD7F6)
    static let tertiaryFixed = adaptive(light: 0xACEDFF, dark: 0x0E3D4A)
    static let onTertiaryFixed = adaptive(light: 0x001F26, dark: 0xACEDFF)

    static let inverseSurface = adaptive(light: 0x213145, dark: 0x1A2436)
    static let onBackgroundDark = Color(hex: 0x0B1C30)
    static let error = adaptive(light: 0xBA1A1A, dark: 0xFF6B6B)
    static let errorContainer = adaptive(light: 0xFFDAD6, dark: 0x4E1B1B)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(
            UIColor { traits in
                traits.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
            }
        )
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

private extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1.0) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255.0
        let green = CGFloat((hex >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hex & 0xFF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}

struct SereneCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 22
    var background: Color = SereneColor.surfaceLowest

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(SereneColor.outlineVariant.opacity(0.28), lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.035), radius: 10, x: 0, y: 4)
    }
}

extension View {
    func sereneCard(cornerRadius: CGFloat = 22, background: Color = SereneColor.surfaceLowest) -> some View {
        modifier(SereneCardModifier(cornerRadius: cornerRadius, background: background))
    }
}
