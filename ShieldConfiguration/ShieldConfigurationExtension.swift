import ManagedSettings
import ManagedSettingsUI
import UIKit

final class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemMaterial,
            backgroundColor: .systemBackground,
            icon: UIImage(systemName: "bell.badge.fill"),
            title: ShieldConfiguration.Label(
                text: "Before you continue…",
                color: .label
            ),
            subtitle: ShieldConfiguration.Label(
                text: "Remember to turn off Save Video before posting.",
                color: .secondaryLabel
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Got it",
                color: .white
            ),
            primaryButtonBackgroundColor: .label,
            secondaryButtonLabel: ShieldConfiguration.Label(
                text: "Later",
                color: .label
            )
        )
    }
}
