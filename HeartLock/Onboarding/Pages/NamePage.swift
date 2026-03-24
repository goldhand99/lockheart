//
//  NamePage.swift
//  HeartLock
//
//  Onboarding page that asks the user for their name with a styled TextField.
//

import SwiftUI

struct NamePage: View {

    @ObservedObject var coordinator: OnboardingCoordinator
    @ObservedObject var viewModel: OnboardingViewModel
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        OnboardingPageContainerView(
            page: .name,
            coordinator: coordinator,
            canAdvance: !viewModel.userName.trimmingCharacters(in: .whitespaces).isEmpty,
            onNext: {
                coordinator.advance()
            }
        ) {
            VStack(spacing: 32) {
                Spacer()

                Text("What is your name?")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                // Styled text field with accent underline
                VStack(spacing: 4) {
                    TextField("", text: $viewModel.userName)
                        .placeholder(when: viewModel.userName.isEmpty) {
                            Text("Enter your name")
                                .foregroundColor(.white.opacity(0.3))
                        }
                        .font(.system(size: 22, weight: .medium, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.words)
                        .focused($isFieldFocused)
                        .padding(.vertical, 12)

                    // Accent underline
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [HeartColors.heartPink, HeartColors.heartRed],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 2)
                        .frame(maxWidth: 220)
                }

                Spacer()
                Spacer()
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isFieldFocused = true
                }
            }
        }
    }
}

// MARK: - Placeholder Modifier

private extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .center,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

#Preview {
    NamePage(
        coordinator: OnboardingCoordinator(),
        viewModel: OnboardingViewModel()
    )
}
