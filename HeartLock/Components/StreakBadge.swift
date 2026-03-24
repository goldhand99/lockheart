//
//  StreakBadge.swift
//  HeartLock
//
//  Circular badge that displays a streak count with fire emoji and animation.
//

import SwiftUI

/// A circular badge showing the current streak count.
///
/// When `count` exceeds 7 the border turns gold to signal an impressive streak.
/// The fire emoji gently bounces to draw attention.
struct StreakBadge: View {

    let count: Int

    @State private var fireScale: CGFloat = 1.0
    @State private var glowOpacity: Double = 0.0

    private var isHighStreak: Bool { count > 7 }

    private var borderGradient: LinearGradient {
        if isHighStreak {
            return LinearGradient(
                colors: [HeartColors.heartGold, HeartColors.heartGold.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        return LinearGradient(
            colors: [HeartColors.heartRed, HeartColors.heartPink],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        VStack(spacing: 2) {
            Text("\u{1F525}")
                .font(.system(size: 28))
                .scaleEffect(fireScale)

            Text("\(count)")
                .font(.title2.bold().monospacedDigit())
                .foregroundColor(.white)
        }
        .frame(width: 80, height: 80)
        .background(
            Circle()
                .fill(HeartColors.cardBg)
        )
        .overlay(
            Circle()
                .strokeBorder(borderGradient, lineWidth: isHighStreak ? 3 : 2)
        )
        .shadow(
            color: isHighStreak
                ? HeartColors.heartGold.opacity(glowOpacity)
                : HeartColors.heartRed.opacity(glowOpacity * 0.5),
            radius: isHighStreak ? 12 : 6,
            x: 0, y: 0
        )
        .onAppear {
            withAnimation(
                .easeInOut(duration: 0.8)
                .repeatForever(autoreverses: true)
            ) {
                fireScale = 1.15
            }
            withAnimation(
                .easeInOut(duration: 1.2)
                .repeatForever(autoreverses: true)
            ) {
                glowOpacity = isHighStreak ? 0.8 : 0.4
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: count)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        HeartColors.background.ignoresSafeArea()
        HStack(spacing: 24) {
            StreakBadge(count: 3)
            StreakBadge(count: 14)
        }
    }
}
