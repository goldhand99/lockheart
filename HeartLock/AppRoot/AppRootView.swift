//
//  AppRootView.swift
//  HeartLock
//
//  Root view that switches between splash, onboarding, and main app
//  based on AppViewModel state. Uses transition animations.
//

import SwiftUI

struct AppRootView: View {

    @EnvironmentObject private var appViewModel: AppViewModel

    var body: some View {
        ZStack {
            HeartColors.background
                .ignoresSafeArea()

            if appViewModel.showSplash {
                SplashView()
                    .transition(.opacity)
            } else if !appViewModel.hasCompletedOnboarding {
                OnboardingContainerView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
            } else {
                MainAppCoordinatorView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
            }
        }
        .animation(.easeInOut(duration: 0.5), value: appViewModel.showSplash)
        .animation(.easeInOut(duration: 0.5), value: appViewModel.hasCompletedOnboarding)
    }
}

