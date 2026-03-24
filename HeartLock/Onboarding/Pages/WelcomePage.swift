//
//  WelcomePage.swift
//  HeartLock
//
//  The hero landing page of onboarding — a full-screen deep rose gradient
//  with an animated beating heart, typewriter dialogue, floating hearts,
//  and a pulsing call-to-action button.
//

import SwiftUI

struct WelcomePage: View {

    @ObservedObject var coordinator: OnboardingCoordinator

    // MARK: - Animation State

    @State private var heartScale: CGFloat = 1.0
    @State private var heartGlow: CGFloat = 0.4
    @State private var visibleCharacters: Int = 0
    @State private var currentLineIndex: Int = 0
    @State private var showButton: Bool = false
    @State private var buttonOpacity: Double = 0
    @State private var buttonScale: CGFloat = 0.95
    @State private var floatingHearts: [FloatingHeart] = []

    // MARK: - Dialogue Lines

    private let lines: [(text: String, pause: Double)] = [
        ("Hey you... \u{1F4AD}", 1.5),
        ("Every morning, your phone locks.", 1.0),
        ("Until you reach out to the one you love. \u{1F495}", 1.0),
        ("That is HeartLock.", 1.0),
        ("Ready?", 0.6)
    ]

    // MARK: - Body

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [HeartColors.heartRed, HeartColors.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Floating mini hearts
            ForEach(floatingHearts) { heart in
                Text("\u{2764}\u{FE0F}")
                    .font(.system(size: heart.size))
                    .opacity(heart.opacity)
                    .offset(x: heart.x, y: heart.y)
            }

            // Main content
            VStack(spacing: 0) {
                Spacer()

                // Beating heart
                heartView
                    .padding(.bottom, 32)

                // Speech bubble with typewriter text
                speechBubble
                    .padding(.horizontal, 32)
                    .padding(.bottom, 40)

                // CTA Button
                if showButton {
                    Button {
                        coordinator.advance()
                    } label: {
                        Text("Let us begin \u{2192}")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 36)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(HeartColors.heartPink.opacity(0.8))
                            )
                            .scaleEffect(buttonScale)
                    }
                    .opacity(buttonOpacity)
                }

                Spacer()
            }
        }
        .onAppear {
            startHeartbeat()
            spawnFloatingHearts()
            startTypewriter()
        }
    }

    // MARK: - Heart View

    private var heartView: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 80))
            .foregroundStyle(
                LinearGradient(
                    colors: [HeartColors.heartPink, HeartColors.heartRed],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .scaleEffect(heartScale)
            .shadow(color: HeartColors.heartRed.opacity(heartGlow), radius: 30, x: 0, y: 0)
            .shadow(color: HeartColors.heartPink.opacity(heartGlow * 0.6), radius: 60, x: 0, y: 0)
    }

    // MARK: - Speech Bubble

    private var speechBubble: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(0...currentLineIndex, id: \.self) { lineIdx in
                if lineIdx < lines.count {
                    let line = lines[lineIdx]
                    let fullText = line.text
                    let chars = lineIdx == currentLineIndex
                        ? String(fullText.prefix(visibleCharacters))
                        : fullText

                    Text(chars)
                        .font(.system(size: 20, weight: .medium, design: .rounded))
                        .foregroundColor(.white)
                        .transition(.opacity)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
    }

    // MARK: - Heartbeat Animation

    private func startHeartbeat() {
        withAnimation(
            .easeInOut(duration: 0.5)
            .repeatForever(autoreverses: true)
        ) {
            heartScale = 1.12
        }

        withAnimation(
            .easeInOut(duration: 0.8)
            .repeatForever(autoreverses: true)
        ) {
            heartGlow = 0.8
        }
    }

    // MARK: - Floating Hearts

    private func spawnFloatingHearts() {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height

        // Create a batch of hearts that float upward
        for i in 0..<12 {
            let delay = Double(i) * 1.2
            let heart = FloatingHeart(
                x: CGFloat.random(in: -screenWidth / 2 ... screenWidth / 2),
                y: screenHeight / 2 + 40,
                size: CGFloat.random(in: 10...22),
                opacity: Double.random(in: 0.15...0.4)
            )
            floatingHearts.append(heart)

            // Animate upward
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                guard let idx = floatingHearts.firstIndex(where: { $0.id == heart.id }) else { return }
                withAnimation(.easeOut(duration: Double.random(in: 5...9))) {
                    floatingHearts[idx].y = -screenHeight / 2 - 60
                    floatingHearts[idx].opacity = 0
                }
            }
        }

        // Repeat the cycle
        DispatchQueue.main.asyncAfter(deadline: .now() + 14) { [self] in
            floatingHearts.removeAll()
            spawnFloatingHearts()
        }
    }

    // MARK: - Typewriter Animation

    private func startTypewriter() {
        typewriteLine(at: 0)
    }

    private func typewriteLine(at index: Int) {
        guard index < lines.count else {
            // All lines typed — show button
            withAnimation(.easeInOut(duration: 0.6)) {
                showButton = true
                buttonOpacity = 1.0
            }
            startButtonPulse()
            return
        }

        currentLineIndex = index
        visibleCharacters = 0
        let line = lines[index]
        let totalChars = line.text.count

        // Reveal characters one at a time
        for charIdx in 1...totalChars {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(charIdx) * 0.04) {
                visibleCharacters = charIdx
            }
        }

        // After the line is fully typed + its pause, move to next line
        let typingDuration = Double(totalChars) * 0.04
        DispatchQueue.main.asyncAfter(deadline: .now() + typingDuration + line.pause) {
            typewriteLine(at: index + 1)
        }
    }

    // MARK: - Button Pulse

    private func startButtonPulse() {
        withAnimation(
            .easeInOut(duration: 1.2)
            .repeatForever(autoreverses: true)
        ) {
            buttonScale = 1.05
        }
    }
}

// MARK: - Floating Heart Model

private struct FloatingHeart: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
}

#Preview {
    WelcomePage(coordinator: OnboardingCoordinator())
}
