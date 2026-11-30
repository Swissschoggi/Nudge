import SwiftUI
import UIKit

struct ShieldPreviewView: View {
    @Environment(\.dismiss) private var dismiss

    let rule: NudgeRule
    let onOutcome: (String) -> Void

    @State private var remainingSeconds: Int
    @State private var holdProgress: Double = 0.0
    @State private var isHolding = false

    init(rule: NudgeRule, onOutcome: @escaping (String) -> Void) {
        self.rule = rule
        self.onOutcome = onOutcome
        _remainingSeconds = State(initialValue: rule.holdToUnlock ? 3 : 0)
    }

    var body: some View {
        ZStack {
            SereneColor.surface.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 14) {
                    Image(systemName: rule.iconSystemName)
                        .font(.system(size: 34, weight: .light))
                        .foregroundColor(SereneColor.primary)

                    Text(rule.appName.uppercased())
                        .font(.system(size: 12, weight: .semibold))
                        .tracking(1.6)
                        .foregroundColor(SereneColor.onSurfaceVariant)

                    Text("\u{201C}\(rule.message)\u{201D}")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundColor(SereneColor.onSurface)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 36)

                Spacer()

                VStack(spacing: 8) {
                    if rule.holdToUnlock && remainingSeconds > 0 {
                        holdButton
                    } else {
                        Button {
                            completeContinue()
                        } label: {
                            Text("Got it")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Capsule().fill(SereneColor.primary))
                        }
                    }

                    Button("Later") {
                        onOutcome("Paused")
                        dismiss()
                    }
                    .font(.system(size: 15))
                    .foregroundColor(SereneColor.onSurfaceVariant)
                    .frame(height: 44)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 24)
            }
        }
        .task {
            if rule.holdToUnlock {
                await runCountdown()
            }
        }
    }

    private var holdButton: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(SereneColor.surfaceContainer)
                .frame(height: 50)

            GeometryReader { geo in
                Capsule()
                    .fill(SereneColor.primary)
                    .frame(width: max(0, geo.size.width * holdProgress), height: 50)
            }
            .frame(height: 50)

            Text(isHolding ? "Keep holding…" : "Hold to open (\(remainingSeconds)s)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isHolding ? .white : SereneColor.onSurface)
                .frame(maxWidth: .infinity)
        }
        .onLongPressGesture(minimumDuration: 2.5, maximumDistance: 40, pressing: { pressing in
            isHolding = pressing
            withAnimation(.linear(duration: pressing ? 2.5 : 0.2)) {
                holdProgress = pressing ? 1.0 : 0.0
            }
        }, perform: {
            completeContinue()
        })
    }

    private func completeContinue() {
        if rule.hapticEnabled {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
        onOutcome("Mindful entry")
        dismiss()
    }

    @MainActor
    private func runCountdown() async {
        for step in 1...3 {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            if Task.isCancelled { return }
            remainingSeconds = max(0, 3 - step)
        }
    }
}
