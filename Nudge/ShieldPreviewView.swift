import SwiftUI
import UIKit

struct ShieldPreviewView: View {
    @Environment(\.dismiss) private var dismiss

    let rule: NudgeRule
    let onOutcome: (String) -> Void

    @State private var pauseProgress: Double = 0.0
    @State private var remainingSeconds: Int = 3
    @State private var holdProgress: Double = 0.0
    @State private var isHoldingUnlock = false
    @State private var statusBanner: String?

    private let pauseDurationSeconds = 3

    var body: some View {
        ZStack {
            SereneColor.surface.ignoresSafeArea()

            RadialGradient(
                colors: [SereneColor.primary.opacity(0.12), Color.clear],
                center: .center,
                startRadius: 10,
                endRadius: 240
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                topContextPill
                    .padding(.top, 18)

                Spacer()

                VStack(spacing: 24) {
                    bellShieldHero

                    VStack(spacing: 8) {
                        Text("Before you continue…")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundColor(SereneColor.onSurface)

                        Text("Take a calm second to confirm your intent and reset your mind.")
                            .font(.system(size: 14))
                            .foregroundColor(SereneColor.onSurfaceVariant)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 270)
                    }

                    reminderQuoteCard

                    mindfulPauseBar
                }
                .padding(.horizontal, 24)

                Spacer()

                actionButtons
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
            }
        }
        .task {
            await runMindfulCountdown()
        }
    }

    private var topContextPill: some View {
        HStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color.clear)
                    .background(rule.iconStyle.backgroundView)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .frame(width: 22, height: 22)
                Image(systemName: rule.iconSystemName)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(rule.iconStyle.foregroundColor)
            }

            Text("Opening \(rule.appName)")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(SereneColor.onSurfaceVariant)

            Circle()
                .fill(SereneColor.primaryContainer)
                .frame(width: 6, height: 6)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(SereneColor.surfaceHigh.opacity(0.75))
        )
    }

    private var bellShieldHero: some View {
        ZStack {
            Circle()
                .fill(SereneColor.primary.opacity(0.12))
                .frame(width: 132, height: 132)
                .blur(radius: 16)

            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(SereneColor.inverseSurface)
                .frame(width: 108, height: 108)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.18), radius: 20, x: 0, y: 10)

            ZStack(alignment: .topTrailing) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 42))
                    .foregroundColor(.white)

                Circle()
                    .fill(SereneColor.primaryContainer)
                    .frame(width: 16, height: 16)
                    .overlay(
                        Circle()
                            .stroke(SereneColor.inverseSurface, lineWidth: 2.5)
                    )
                    .offset(x: 3, y: -2)
            }
        }
    }

    private var reminderQuoteCard: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(SereneColor.primaryFixed)
                    .frame(width: 30, height: 30)
                Image(systemName: "quote.opening")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(SereneColor.primary)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("“\(rule.message)”")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(SereneColor.onSurface)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(SereneColor.primary)
                    Text(rule.cooldown.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(SereneColor.onSurfaceVariant)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(18)
        .sereneCard(cornerRadius: 22)
    }

    private var mindfulPauseBar: some View {
        VStack(spacing: 8) {
            HStack {
                HStack(spacing: 6) {
                    Circle()
                        .fill(SereneColor.primary)
                        .frame(width: 6, height: 6)
                    Text(rule.holdToUnlock ? "Hold-to-Unlock Active" : "Mindful Pause")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(SereneColor.onSurfaceVariant)
                }

                Spacer()

                Text(remainingSeconds > 0 ? "\(remainingSeconds)s" : (statusBanner ?? "Ready"))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(SereneColor.primary)
            }

            GeometryReader { geometry in
                let fraction = rule.holdToUnlock ? max(pauseProgress, holdProgress) : pauseProgress
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(SereneColor.surfaceHigh)
                        .frame(height: 5)
                    Capsule()
                        .fill(SereneColor.primary)
                        .frame(width: max(0, geometry.size.width * fraction), height: 5)
                        .animation(.easeOut(duration: 0.25), value: fraction)
                }
            }
            .frame(height: 5)
        }
        .padding(.horizontal, 4)
    }

    private var actionButtons: some View {
        VStack(spacing: 10) {
            if rule.holdToUnlock {
                holdToUnlockButton
            } else {
                Button {
                    completeContinue()
                } label: {
                    HStack(spacing: 8) {
                        Text("Got it")
                        Image(systemName: "arrow.right")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        Capsule()
                            .fill(remainingSeconds > 0 ? SereneColor.primary.opacity(0.6) : SereneColor.primary)
                    )
                }
                .disabled(remainingSeconds > 0)
            }

            Button {
                onOutcome("Paused")
                dismiss()
            } label: {
                Text("Later")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(SereneColor.onSurface)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Capsule().fill(SereneColor.surfaceHigh.opacity(0.75)))
            }
        }
    }

    private var holdToUnlockButton: some View {
        ZStack {
            Capsule()
                .fill(SereneColor.primary)
                .frame(height: 52)

            HStack(spacing: 8) {
                Image(systemName: isHoldingUnlock ? "hand.tap.fill" : "lock.open")
                Text(isHoldingUnlock ? "Keep holding…" : "Hold 3s to Continue")
            }
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.white)
        }
        .onLongPressGesture(minimumDuration: 2.4, maximumDistance: 40, pressing: { pressing in
            isHoldingUnlock = pressing
            if pressing {
                withAnimation(.linear(duration: 2.4)) {
                    holdProgress = 1.0
                }
            } else {
                withAnimation(.easeOut(duration: 0.2)) {
                    holdProgress = 0.0
                }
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
        statusBanner = "Resumed"
        onOutcome("Mindful entry")
        dismiss()
    }

    @MainActor
    private func runMindfulCountdown() async {
        for step in 1...pauseDurationSeconds {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            if Task.isCancelled { return }
            remainingSeconds = max(0, pauseDurationSeconds - step)
            pauseProgress = Double(step) / Double(pauseDurationSeconds)
        }
    }
}
