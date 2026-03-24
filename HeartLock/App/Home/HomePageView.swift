//
//  HomePageView.swift
//  HeartLock
//
//  The key screen of HeartLock.
//
//  LOCKED state:  Dark background, glowing pulsing heart, lock message,
//                 big "Message [Partner]" button that opens SMS, then
//                 verifies and unlocks after returning.
//
//  UNLOCKED state: Heart breaks open with particle effects,
//                  streak display, partner status.
//

import SwiftUI

struct HomePageView: View {

    @EnvironmentObject private var coordinator: HomeCoordinator
    @StateObject private var viewModel = HomeViewModel()

    @State private var showParticles: Bool = false

    var body: some View {
        ZStack {
            HeartColors.background
                .ignoresSafeArea()

            if viewModel.isVerifying {
                verifyingView
            } else if viewModel.isLocked {
                lockedView
            } else {
                unlockedView
            }
        }
        .onAppear {
            viewModel.refreshState()
        }
    }

    // MARK: - Locked State

    private var lockedView: some View {
        VStack(spacing: 28) {
            Spacer()

            // Glowing pulsing HeartLockView
            HeartLockView(isLocked: .constant(true))

            Text("Your phone is locked \u{1F512}")
                .font(.title2.bold())
                .foregroundColor(.white)

            Text("Send \(viewModel.partnerName) a message to unlock everything")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()

            // Big message button
            Button(action: viewModel.sendMessage) {
                HStack(spacing: 12) {
                    Text("Message \(viewModel.partnerName) \u{1F4AC}")
                        .font(.title3.bold())
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(
                    LinearGradient(
                        colors: [HeartColors.heartRed, HeartColors.heartPink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(20)
                .shadow(color: HeartColors.heartRed.opacity(0.5), radius: 16, x: 0, y: 8)
            }
            .padding(.horizontal, 24)

            // Check if message was sent when scene becomes active
            if viewModel.hasSentMessage {
                Button(action: viewModel.confirmMessageSent) {
                    Text("I sent the message!")
                        .font(.headline)
                        .foregroundColor(HeartColors.heartPink)
                        .padding(.vertical, 12)
                }
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            // Streak counter at bottom
            streakBadge
                .padding(.bottom, 16)
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.hasSentMessage)
    }

    // MARK: - Verifying State

    private var verifyingView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(HeartColors.heartGold)
                .scaleEffect(1.0)
                .heartbeat(minScale: 0.85, maxScale: 1.15)

            Text("Verifying...")
                .font(.title2.bold())
                .foregroundColor(.white)
                .gentlePulse()

            Spacer()
        }
    }

    // MARK: - Unlocked State

    private var unlockedView: some View {
        ZStack {
            // Particle effects
            if showParticles {
                ParticleView()
                    .ignoresSafeArea()
            }

            VStack(spacing: 24) {
                Spacer()

                // Broken-open heart
                HeartLockView(isLocked: .constant(false))

                Text("Unlocked! \u{1F496} Day \(viewModel.streakCount) streak")
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Text(viewModel.partnerStatus)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))

                Spacer()

                streakBadge
                    .padding(.bottom, 16)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                showParticles = true
            }
        }
    }

    // MARK: - Subviews

    private var streakBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: "flame.fill")
                .foregroundColor(HeartColors.heartGold)
            Text("\(viewModel.streakCount) day streak")
                .font(.subheadline.bold())
                .foregroundColor(HeartColors.heartGold)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(HeartColors.cardBg)
        .cornerRadius(20)
    }
}

// MARK: - Particle View (confetti-like)

private struct ParticleView: View {

    @State private var particles: [Particle] = []

    struct Particle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        let size: CGFloat
        let color: Color
        let opacity: Double
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { p in
                    Circle()
                        .fill(p.color)
                        .frame(width: p.size, height: p.size)
                        .opacity(p.opacity)
                        .position(x: p.x, y: p.y)
                }
            }
            .onAppear {
                generateParticles(in: geo.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func generateParticles(in size: CGSize) {
        let colors: [Color] = [
            HeartColors.heartRed,
            HeartColors.heartPink,
            HeartColors.heartGold,
            HeartColors.accentPurple
        ]

        for _ in 0..<30 {
            let particle = Particle(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 4...10),
                color: colors.randomElement() ?? HeartColors.heartPink,
                opacity: Double.random(in: 0.3...0.8)
            )
            particles.append(particle)
        }

        // Animate particles fading out
        withAnimation(.easeOut(duration: 3.0)) {
            particles = particles.map { p in
                Particle(
                    x: p.x + CGFloat.random(in: -40...40),
                    y: p.y - CGFloat.random(in: 50...150),
                    size: p.size,
                    color: p.color,
                    opacity: 0
                )
            }
        }
    }
}
