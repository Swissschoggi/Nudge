import FamilyControls
import Foundation
import ManagedSettings

enum ActivityAuthorizationState: Equatable {
    case approved
    case denied
    case notDetermined
    case unavailable
}

/// Single seam between the app and Apple's Screen Time stack.
///
/// `SystemActivityMonitoringService` is the production implementation: FamilyControls
/// for authorization, ManagedSettings for shield application. DeviceActivity usage
/// reporting is not wired up yet — when it is, it belongs behind this protocol too;
/// until then usage data reaches the app through `UsageLog`.
///
/// The Simulator gets its own conformance (`SimulatorActivityMonitoringService`,
/// simulator-only file) so no mock behaviour can ship on a physical device.
@MainActor
protocol ActivityMonitoringService: AnyObject {
    var authorizationState: ActivityAuthorizationState { get }

    func requestAuthorization() async throws

    /// Pushes the current selection into the ManagedSettings shield store.
    /// `shieldActive` is false when nothing is selected or no rule is enabled.
    func applyShield(selection: FamilyActivitySelection, shieldActive: Bool)
}

@MainActor
final class SystemActivityMonitoringService: ActivityMonitoringService {
    /// Lazy so that merely constructing the service never touches ManagedSettings.
    private lazy var shieldStore = ManagedSettingsStore()

    var authorizationState: ActivityAuthorizationState {
        switch AuthorizationCenter.shared.authorizationStatus {
        case .approved:
            return .approved
        case .denied:
            return .denied
        case .notDetermined:
            return .notDetermined
        @unknown default:
            return .unavailable
        }
    }

    func requestAuthorization() async throws {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
    }

    func applyShield(selection: FamilyActivitySelection, shieldActive: Bool) {
        shieldStore.shield.applications = shieldActive ? selection.applicationTokens : nil
        shieldStore.shield.applicationCategories =
            shieldActive && !selection.categoryTokens.isEmpty
                ? .specific(selection.categoryTokens)
                : nil
        shieldStore.shield.webDomains = shieldActive ? selection.webDomainTokens : nil
    }
}
