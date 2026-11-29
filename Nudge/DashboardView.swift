import SwiftUI
import FamilyControls

struct DashboardView: View {
    @State private var isPickerPresented = false
    @State private var selection = FamilyActivitySelection()
    @State private var authorizationMessage = "Not authorized"

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "bell.badge")
                    .font(.system(size: 48, weight: .light))
                    .foregroundStyle(.primary)

                Text("Nudge")
                    .font(.largeTitle.bold())

                Text("A little reminder before you open an app.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Text(authorizationMessage)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Button("Request Screen Time Access") {
                    Task {
                        do {
                            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
                            authorizationMessage = "Authorization granted"
                        } catch {
                            authorizationMessage = "Authorization failed: \(error.localizedDescription)"
                        }
                    }
                }
                .buttonStyle(.borderedProminent)

                Button("Choose Apps") {
                    isPickerPresented = true
                }
                .buttonStyle(.bordered)

                Text("Selected apps: \(selection.applicationTokens.count)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding(24)
            .navigationTitle(" ")
            .navigationBarTitleDisplayMode(.inline)
            .familyActivityPicker(isPresented: $isPickerPresented, selection: $selection)
        }
    }
}
