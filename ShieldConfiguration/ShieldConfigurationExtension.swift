import ManagedSettings
import ManagedSettingsUI
import UIKit

final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    private static let sereneIndigo = UIColor(red: 70 / 255, green: 72 / 255, blue: 212 / 255, alpha: 1)
    private static let sereneCanvas = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 9 / 255, green: 10 / 255, blue: 15 / 255, alpha: 1)
            : UIColor(red: 248 / 255, green: 249 / 255, blue: 255 / 255, alpha: 1)
    }
    private static let sereneOnSurface = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 241 / 255, green: 245 / 255, blue: 255 / 255, alpha: 1)
            : UIColor(red: 11 / 255, green: 28 / 255, blue: 48 / 255, alpha: 1)
    }
    private static let sereneOnSurfaceVariant = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 168 / 255, green: 179 / 255, blue: 200 / 255, alpha: 1)
            : UIColor(red: 70 / 255, green: 69 / 255, blue: 84 / 255, alpha: 1)
    }

    override func configuration(shielding application: Application) -> ShieldConfiguration {
        makeConfiguration()
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        makeConfiguration()
    }

    private func makeConfiguration() -> ShieldConfiguration {
        let icon = UIImage(systemName: "bell.badge.fill")?
            .withTintColor(Self.sereneIndigo, renderingMode: .alwaysOriginal)

        return ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterial,
            backgroundColor: Self.sereneCanvas,
            icon: icon,
            title: ShieldConfiguration.Label(
                text: "Before you continue…",
                color: Self.sereneOnSurface
            ),
            subtitle: ShieldConfiguration.Label(
                text: "Remember to turn off Save Video before posting.",
                color: Self.sereneOnSurfaceVariant
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Got it",
                color: .white
            ),
            primaryButtonBackgroundColor: Self.sereneIndigo,
            secondaryButtonLabel: ShieldConfiguration.Label(
                text: "Later",
                color: Self.sereneOnSurface
            )
        )
    }
}
