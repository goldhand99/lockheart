//
//  HeartLockView.swift
//  HeartLock
//
//  Animated heart view that transitions between locked and unlocked states.
//

import SwiftUI

/// A large, animated heart that visually represents a locked or unlocked state.
///
/// **Locked** — padlock overlaid on a pulsing heart with an ominous red/rose glow.
/// **Unlocked** — the heart splits open with a spring animation and emits a golden glow.
struct HeartLockView: View {

    @Binding var isLocked: Bool

    // MARK: - Animation State

    @State private var pulseScale: CGFloat = 1.0
    @State private var glowOpacity: Double = 0.4
    @State private var glowRadius: CGFloat = 12
    @State private var shakeOffset: CGFloat = 0
    @State private var splitOffset: CGFloat = 0
    @State private var celebrationScale: CGFloat = 0.0
    @State private var particleOpacity: Double = 0.0
    @State private var rotationAngle: Double = 0

    private let heartSize: CGFloat = 220

    // MARK: - Body

    var body: some View {
        ZStack {
            // Background glow layer
            backgroundGlow

            // Heart halves (visible when unlocked)
            if !isLocked {
                unlockedHeart
                    .transition(.opacity)
            }

            // Solid heart (visible when locked)
            if isLocked {
                lockedHeart
                    .transition(.opacity)
            }

            // Overlay icon
            overlayIcon
        }
        .frame(width: heartSize * 1.6, height: heartSize * 1.6)
        .onChange(of: isLocked) { _, newValue in
            if newValue {
                transitionToLocked()
            } else {
                transitionToUnlocked()
            }
        }
        .onAppear {
            if isLocked {
                startPulse()
            } else {
                applyUnlockedResting()
            }
        }
    }

    // MARK: - Locked Heart

    private var lockedHeart: some View {
        heartShape
            .fill(
                LinearGradient(
                    colors: [HeartColors.heartRed, HeartColors.heartPink],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: heartSize, height: heartSize)
            .scaleEffect(pulseScale)
            .shadow(color: HeartColors.heartRed.opacity(glowOpacity), radius: glowRadius, x: 0, y: 0)
            .shadow(color: HeartColors.heartPink.opacity(glowOpacity * 0.6), radius: glowRadius * 1.5, x: 0, y: 4)
            .offset(x: shakeOffset)
    }

    // MARK: - Unlocked Heart

    private var unlockedHeart: some View {
        HStack(spacing: 4) {
            // Left half
            heartShape
                .fill(
                    LinearGradient(
                        colors: [HeartColors.heartPink, HeartColors.heartGold.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: heartSize * 0.52, height: heartSize)
                .clipShape(Rectangle().offset(x: 0))
                .mask(
                    HStack(spacing: 0) {
                        Rectangle().frame(width: heartSize * 0.52)
                        Spacer(minLength: 0)
                    }
                    .frame(width: heartSize)
                )
                .offset(x: -splitOffset)
                .rotationEffect(.degrees(-splitOffset * 0.08), anchor: .bottom)

            // Right half
            heartShape
                .fill(
                    LinearGradient(
                        colors: [HeartColors.heartGold.opacity(0.7), HeartColors.heartPink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: heartSize * 0.52, height: heartSize)
                .clipShape(Rectangle().offset(x: 0))
                .mask(
                    HStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Rectangle().frame(width: heartSize * 0.52)
                    }
                    .frame(width: heartSize)
                )
                .offset(x: splitOffset)
                .rotationEffect(.degrees(splitOffset * 0.08), anchor: .bottom)
        }
        .shadow(color: HeartColors.heartGold.opacity(glowOpacity), radius: glowRadius, x: 0, y: 0)
    }

    // MARK: - Background Glow

    private var backgroundGlow: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: isLocked
                        ? [HeartColors.heartRed.opacity(0.3), Color.clear]
                        : [HeartColors.heartGold.opacity(0.35), Color.clear],
                    center: .center,
                    startRadius: 20,
                    endRadius: heartSize
                )
            )
            .frame(width: heartSize * 1.5, height: heartSize * 1.5)
            .scaleEffect(celebrationScale > 0 ? 1.0 + celebrationScale * 0.3 : (isLocked ? pulseScale : 1.0))
            .opacity(isLocked ? glowOpacity : (celebrationScale > 0 ? 0.9 : 0.5))
    }

    // MARK: - Overlay Icon

    private var overlayIcon: some View {
        Group {
            if isLocked {
                Image(systemName: "lock.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white.opacity(0.95), .white.opacity(0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
                    .scaleEffect(pulseScale * 0.95)
                    .offset(x: shakeOffset, y: 8)
                    .transition(.scale.combined(with: .opacity))
            } else {
                Image(systemName: "lock.open.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [HeartColors.heartGold, .white],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: HeartColors.heartGold.opacity(0.6), radius: 8, x: 0, y: 2)
                    .scaleEffect(celebrationScale > 0 ? 1.0 + celebrationScale * 0.15 : 1.0)
                    .rotationEffect(.degrees(rotationAngle))
                    .offset(y: 8)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.6), value: isLocked)
    }

    // MARK: - Heart Shape

    private var heartShape: some Shape {
        HeartShape()
    }

    // MARK: - Animations

    private func startPulse() {
        // Pulse scale
        withAnimation(
            .easeInOut(duration: 1.0)
            .repeatForever(autoreverses: true)
        ) {
            pulseScale = 1.07
        }

        // Glow intensity
        withAnimation(
            .easeInOut(duration: 1.3)
            .repeatForever(autoreverses: true)
        ) {
            glowOpacity = 0.8
            glowRadius = 28
        }

        // Subtle shake
        withAnimation(
            .easeInOut(duration: 0.15)
            .repeatForever(autoreverses: true)
            .delay(2.0)
        ) {
            shakeOffset = 1.5
        }

        splitOffset = 0
        celebrationScale = 0
        rotationAngle = 0
    }

    private func transitionToLocked() {
        // Reset unlocked state
        withAnimation(.easeIn(duration: 0.3)) {
            splitOffset = 0
            celebrationScale = 0
            rotationAngle = 0
        }

        // Start locked pulse after close
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            pulseScale = 1.0
            glowOpacity = 0.4
            glowRadius = 12
            shakeOffset = 0
            startPulse()
        }
    }

    private func transitionToUnlocked() {
        // Stop pulse — reset to baseline
        pulseScale = 1.0
        glowOpacity = 0.5
        glowRadius = 16
        shakeOffset = 0

        // Split open
        withAnimation(.spring(response: 0.6, dampingFraction: 0.55, blendDuration: 0.3)) {
            splitOffset = 30
        }

        // Golden glow burst
        withAnimation(.easeOut(duration: 0.7)) {
            glowOpacity = 1.0
            glowRadius = 40
        }

        // Celebration scale ring
        withAnimation(.spring(response: 0.5, dampingFraction: 0.5).delay(0.15)) {
            celebrationScale = 1.0
        }

        // Icon wiggle
        withAnimation(
            .spring(response: 0.3, dampingFraction: 0.3)
            .repeatCount(3, autoreverses: true)
            .delay(0.2)
        ) {
            rotationAngle = 12
        }

        // Settle the glow
        withAnimation(.easeInOut(duration: 1.5).delay(0.8)) {
            glowOpacity = 0.5
            glowRadius = 20
            celebrationScale = 0.0
            rotationAngle = 0
        }
    }

    private func applyUnlockedResting() {
        splitOffset = 30
        glowOpacity = 0.5
        glowRadius = 20
        celebrationScale = 0
        rotationAngle = 0
    }
}

// MARK: - Heart Shape Path

private struct HeartShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        path.move(to: CGPoint(x: w * 0.5, y: h * 0.25))

        // Left curve
        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.9),
            control1: CGPoint(x: w * -0.05, y: h * -0.15),
            control2: CGPoint(x: w * 0.0, y: h * 0.6)
        )

        // Right curve
        path.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.25),
            control1: CGPoint(x: w * 1.0, y: h * 0.6),
            control2: CGPoint(x: w * 1.05, y: h * -0.15)
        )

        path.closeSubpath()
        return path
    }
}

// MARK: - Preview

#Preview("Locked") {
    ZStack {
        HeartColors.background.ignoresSafeArea()
        HeartLockView(isLocked: .constant(true))
    }
}

#Preview("Unlocked") {
    ZStack {
        HeartColors.background.ignoresSafeArea()
        HeartLockView(isLocked: .constant(false))
    }
}
