#if targetEnvironment(simulator)
import FamilyControls
import Foundation

/// Simulator conformance for `ActivityMonitoringService`.
///
/// Authorization still goes through the real FamilyControls API so the UI stays
/// honest (it fails, and `NudgeStore` surfaces "Simulator Mode"). Shield
/// application is deliberately a no-op: ManagedSettings is unusable without
/// Family Controls authorization and touching the shield store on the Simulator
/// raises a passcode prompt. Shielding stays a device-only concern.
@MainActor
final class SimulatorActivityMonitoringService: ActivityMonitoringService {
    private let system = SystemActivityMonitoringService()

    var authorizationState: ActivityAuthorizationState {
        system.authorizationState
    }

    func requestAuthorization() async throws {
        try await system.requestAuthorization()
    }

    func applyShield(selection: FamilyActivitySelection, shieldActive: Bool) {
        // No-op on purpose — see the type documentation above.
    }
}
#endif
