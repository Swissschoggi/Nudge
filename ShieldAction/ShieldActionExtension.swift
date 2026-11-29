import FamilyControls
import ManagedSettings

final class ShieldActionExtension: ShieldActionDelegate {
    override func handle(
        action: ShieldAction,
        for application: ApplicationToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) {
        // Prototype only:
        // .close closes the shielded app. It does not mean "dismiss the shield
        // and resume the app". We'll validate the best continuation behaviour
        // on a real device before implementing reminder completion.
        switch action {
        case .primaryButtonPressed:
            completionHandler(.close)
        case .secondaryButtonPressed:
            completionHandler(.defer)
        @unknown default:
            completionHandler(.none)
        }
    }
}
