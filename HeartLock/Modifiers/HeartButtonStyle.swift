//
//  HeartButtonStyle.swift
//  HeartLock
//
//  Custom ButtonStyle with press-scale, haptic feedback, and gradient background.
//

import SwiftUI

/// A `ButtonStyle` that applies the HeartLock look-and-feel to any `Button`.
///
/// Features:
/// - Scale-down press effect (0.95)
/// - Haptic feedback on press via `UIImpactFeedbackGenerator`
/// - `heartRed` to `heartPink` gradient background
/// - 16 pt rounded corners, white bold text, and a subtle shadow
struct HeartButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.bold())
            .foregroundColor(.white)
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [HeartColors.heartRed, HeartColors.heartPink],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(
                color: HeartColors.heartRed.opacity(configuration.isPressed ? 0.2 : 0.4),
                radius: configuration.isPressed ? 4 : 8,
                x: 0,
                y: configuration.isPressed ? 2 : 4
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, isPressed in
                if isPressed {
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                }
            }
    }
}

// MARK: - Convenience extension

extension ButtonStyle where Self == HeartButtonStyle {
    /// The standard HeartLock gradient button style.
    static var heart: HeartButtonStyle { HeartButtonStyle() }
}

// MARK: - Preview

#Preview {
    ZStack {
        HeartColors.background.ignoresSafeArea()

        VStack(spacing: 20) {
            Button("Continue") {}
                .buttonStyle(.heart)

            Button("Unlock Heart") {}
                .buttonStyle(.heart)
        }
        .padding()
    }
}
