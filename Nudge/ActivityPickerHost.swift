import FamilyControls
import SwiftUI

/// Presents the app-selection UI on top of `content`.
///
/// - Device: the real `FamilyActivityPicker`.
/// - Simulator: a lightweight sheet of dummy apps, because the real picker cannot
///   enumerate installed applications there (it only ever shows categories).
///
/// The Simulator branch is the only place that references mock UI, and it is compiled
/// out of physical device builds.
struct ActivityPickerHost: ViewModifier {
    @ObservedObject var store: NudgeStore
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        #if targetEnvironment(simulator)
        content.sheet(isPresented: $isPresented) {
            SimulatorAppPickerSheet(store: store)
        }
        #else
        content.familyActivityPicker(isPresented: $isPresented, selection: $store.selection)
        #endif
    }
}

/// Used where a Simulator-only modifier would otherwise be needed on device.
struct PassthroughModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
    }
}
