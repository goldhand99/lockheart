//
//  PermissionsPage.swift
//  HeartLock
//
//  Explains the FamilyControls / Screen Time permission and provides a
//  button to request authorization.
//

import SwiftUI
import FamilyControls

struct PermissionsPage: View {

    @ObservedObject var coordinator: OnboardingCoordinator
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        OnboardingPageContainerView(
            page: .permissions,
            coordinator: coordinator,
            canAdvance: viewModel.isAuthorized,
            onNext: {
                coordinator.advance()
            }
        ) {
            VStack(spacing: 28) {
                Spacer()

                // Icon
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [HeartColors.heartPink, HeartColors.accentPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .padding(.bottom, 8)

                // Explanation
                VStack(spacing: 16) {
                    Text("HeartLock needs Screen Time permission to block apps until you message your partner.")
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("This uses Apple\u{2019}s official Screen Time API \u{2014} the same one used by Opal and parental controls.")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.55))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 8)

                // Authorization button
                Button {
                    Task {
                        await viewModel.requestAuthorization()
                    }
                } label: {
                    HStack(spacing: 10) {
                        if viewModel.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else if viewModel.isAuthorized {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        } else {
                            Image(systemName: "hand.raised.fill")
                                .foregroundColor(.white)
                        }

                        Text(viewModel.isAuthorized ? "Permission Granted" : "Grant Permission")
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(viewModel.isAuthorized ? Color.green.opacity(0.25) : HeartColors.heartRed)
                    )
                }
                .disabled(viewModel.isLoading || viewModel.isAuthorized)
                .padding(.horizontal, 8)

                // Error message
                if let error = viewModel.error {
                    Text(error)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.red.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                }

                Spacer()
                Spacer()
            }
        }
    }
}

#Preview {
    PermissionsPage(
        coordinator: OnboardingCoordinator(),
        viewModel: OnboardingViewModel()
    )
}
