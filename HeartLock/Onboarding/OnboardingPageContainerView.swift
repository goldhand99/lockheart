//
//  OnboardingPageContainerView.swift
//  HeartLock
//
//  Reusable container that wraps every onboarding page with consistent
//  padding, a title area, page-indicator dots, and back / next buttons.
//

import SwiftUI

struct OnboardingPageContainerView<Content: View>: View {

    let page: OnboardingPage
    @ObservedObject var coordinator: OnboardingCoordinator
    let canAdvance: Bool
    let onNext: (() -> Void)?
    @ViewBuilder let content: () -> Content

    init(
        page: OnboardingPage,
        coordinator: OnboardingCoordinator,
        canAdvance: Bool = true,
        onNext: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.page = page
        self.coordinator = coordinator
        self.canAdvance = canAdvance
        self.onNext = onNext
        self.content = content
    }

    var body: some View {
        VStack(spacing: 0) {
            // MARK: Title Area
            VStack(spacing: 6) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text(page.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(.top, 24)
            .padding(.bottom, 16)

            // MARK: Page Content
            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Spacer(minLength: 0)

            // MARK: Page Indicator Dots
            HStack(spacing: 8) {
                ForEach(OnboardingPage.allCases) { p in
                    Circle()
                        .fill(p == page ? HeartColors.heartPink : Color.white.opacity(0.25))
                        .frame(width: p == page ? 10 : 7, height: p == page ? 10 : 7)
                        .animation(.easeInOut(duration: 0.25), value: page)
                }
            }
            .padding(.bottom, 20)

            // MARK: Navigation Buttons
            HStack {
                // Back button
                if !coordinator.isFirstPage {
                    Button {
                        coordinator.goBack()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                    }
                }

                Spacer()

                // Next / Finish button
                Button {
                    if let onNext {
                        onNext()
                    } else {
                        coordinator.advance()
                    }
                } label: {
                    Text(coordinator.isLastPage ? "Finish" : "Next")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(canAdvance ? .white : .white.opacity(0.35))
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(canAdvance ? HeartColors.heartRed : HeartColors.cardBg)
                        )
                }
                .disabled(!canAdvance)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(HeartColors.background.ignoresSafeArea())
    }
}
