//
//  OnboardingContainerView.swift
//  HeartLock
//
//  Root container that hosts the onboarding flow, switching between pages
//  based on the OnboardingCoordinator's current page.
//

import SwiftUI

struct OnboardingContainerView: View {

    @StateObject private var coordinator = OnboardingCoordinator()
    @StateObject private var viewModel = OnboardingViewModel()

    var body: some View {
        ZStack {
            HeartColors.background.ignoresSafeArea()

            pageView
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
                .id(coordinator.currentPage)
                .animation(.easeInOut(duration: 0.35), value: coordinator.currentPage)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Page Router

    @ViewBuilder
    private var pageView: some View {
        switch coordinator.currentPage {
        case .welcome:
            WelcomePage(coordinator: coordinator)

        case .name:
            NamePage(coordinator: coordinator, viewModel: viewModel)

        case .permissions:
            PermissionsPage(coordinator: coordinator, viewModel: viewModel)

        case .appPicker:
            AppPickerPage(coordinator: coordinator, viewModel: viewModel)

        case .partnerSetup:
            PartnerSetupPage(coordinator: coordinator, viewModel: viewModel)
        }
    }
}

#Preview {
    OnboardingContainerView()
}
