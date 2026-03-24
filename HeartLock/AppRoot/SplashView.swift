//
//  SplashView.swift
//  HeartLock
//
//  Animated splash screen with a beating heart and fade-in title.
//  Displays for ~2 seconds before AppViewModel dismisses it.
//

import SwiftUI

struct SplashView: View {

    @State private var heartScale: CGFloat = 0.7
    @State private var heartOpacity: Double = 0.0
    @State private var titleOpacity: Double = 0.0

    var body: some View {
        ZStack {
            HeartColors.background
                .ignoresSafeArea()

            VStack(spacing: 32) {
                // Beating Heart
                Image(systemName: "heart.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [HeartColors.heartRed, HeartColors.heartPink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: HeartColors.heartRed.opacity(0.6), radius: 30, x: 0, y: 0)
                    .scaleEffect(heartScale)
                    .opacity(heartOpacity)

                // Title
                Text("HeartLock")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [HeartColors.heartPink, HeartColors.heartRed],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .opacity(titleOpacity)
            }
        }
        .onAppear {
            // Fade in heart
            withAnimation(.easeOut(duration: 0.5)) {
                heartOpacity = 1.0
            }

            // Start heartbeat spring animation
            withAnimation(
                .spring(response: 0.5, dampingFraction: 0.4, blendDuration: 0)
                .repeatForever(autoreverses: true)
            ) {
                heartScale = 1.1
            }

            // Fade in title after brief delay
            withAnimation(.easeIn(duration: 0.6).delay(0.4)) {
                titleOpacity = 1.0
            }
        }
    }
}
