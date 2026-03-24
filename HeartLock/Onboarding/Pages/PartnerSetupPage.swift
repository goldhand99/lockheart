//
//  PartnerSetupPage.swift
//  HeartLock
//
//  Final onboarding page where the user enters their partner's details
//  and either generates or enters a pairing code.
//

import SwiftUI

struct PartnerSetupPage: View {

    @ObservedObject var coordinator: OnboardingCoordinator
    @ObservedObject var viewModel: OnboardingViewModel

    @State private var generatedCode: String = ""
    @State private var enteredCode: String = ""
    @State private var isPairing: Bool = false
    @State private var pairingSuccess: Bool = false
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case partnerName, phone, code
    }

    /// Can finish when partner name and phone are filled.
    private var canFinish: Bool {
        !viewModel.partnerName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !viewModel.partnerPhone.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        OnboardingPageContainerView(
            page: .partnerSetup,
            coordinator: coordinator,
            canAdvance: canFinish,
            onNext: {
                viewModel.completeOnboarding()
            }
        ) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Partner info section
                    VStack(spacing: 18) {
                        sectionHeader("Partner Details")

                        styledField(
                            icon: "person.fill",
                            placeholder: "Partner\u{2019}s name",
                            text: $viewModel.partnerName,
                            field: .partnerName
                        )

                        styledField(
                            icon: "phone.fill",
                            placeholder: "Partner\u{2019}s phone number",
                            text: $viewModel.partnerPhone,
                            field: .phone,
                            keyboardType: .phonePad
                        )
                    }

                    // Pairing code section
                    VStack(spacing: 18) {
                        sectionHeader("Pairing Code")

                        // Generated code display
                        VStack(spacing: 8) {
                            Text("Your code")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.5))

                            if generatedCode.isEmpty {
                                Button {
                                    generatedCode = viewModel.generatePairingCode()
                                } label: {
                                    Text("Generate Code")
                                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 24)
                                        .padding(.vertical, 10)
                                        .background(
                                            Capsule().fill(HeartColors.accentPurple.opacity(0.6))
                                        )
                                }
                            } else {
                                Text(generatedCode)
                                    .font(.system(size: 32, weight: .bold, design: .monospaced))
                                    .foregroundColor(HeartColors.heartGold)
                                    .kerning(6)
                                    .onTapGesture {
                                        UIPasteboard.general.string = generatedCode
                                    }

                                Text("Tap to copy \u{2022} Share this with your partner")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(.white.opacity(0.4))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(HeartColors.cardBg)
                        )

                        // Enter partner's code
                        VStack(spacing: 8) {
                            Text("Enter partner\u{2019}s code")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.5))

                            TextField("", text: $enteredCode)
                                .placeholder(when: enteredCode.isEmpty) {
                                    Text("XXXXXX")
                                        .foregroundColor(.white.opacity(0.2))
                                }
                                .font(.system(size: 24, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.characters)
                                .focused($focusedField, equals: .code)
                                .onChange(of: enteredCode) { _, newValue in
                                    enteredCode = String(newValue.prefix(6)).uppercased()
                                }
                                .padding(.vertical, 8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(HeartColors.cardBg)
                        )

                        // Pair button
                        Button {
                            Task {
                                await pair()
                            }
                        } label: {
                            HStack(spacing: 8) {
                                if isPairing {
                                    ProgressView()
                                        .tint(.white)
                                } else if pairingSuccess {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }

                                Text(pairingSuccess ? "Paired!" : "Pair")
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(enteredCode.count == 6
                                          ? HeartColors.heartRed
                                          : HeartColors.cardBg)
                            )
                        }
                        .disabled(enteredCode.count < 6 || isPairing || pairingSuccess)
                    }
                }
                .padding(.top, 8)
            }
        }
    }

    // MARK: - Helpers

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 15, weight: .semibold, design: .rounded))
            .foregroundColor(HeartColors.heartPink)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func styledField(
        icon: String,
        placeholder: String,
        text: Binding<String>,
        field: Field,
        keyboardType: UIKeyboardType = .default
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(HeartColors.heartPink.opacity(0.7))
                .frame(width: 20)

            TextField("", text: text)
                .placeholder(when: text.wrappedValue.isEmpty) {
                    Text(placeholder)
                        .foregroundColor(.white.opacity(0.3))
                }
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.white)
                .keyboardType(keyboardType)
                .autocorrectionDisabled()
                .textInputAutocapitalization(field == .phone ? .never : .words)
                .focused($focusedField, equals: field)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(HeartColors.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            focusedField == field
                                ? HeartColors.heartPink.opacity(0.5)
                                : Color.white.opacity(0.08),
                            lineWidth: 1
                        )
                )
        )
    }

    private func pair() async {
        isPairing = true
        viewModel.partnerCode = enteredCode
        // Simulate brief network delay for pairing handshake.
        try? await Task.sleep(for: .seconds(1))
        isPairing = false
        pairingSuccess = true
    }
}

// MARK: - Placeholder Modifier

private extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

#Preview {
    PartnerSetupPage(
        coordinator: OnboardingCoordinator(),
        viewModel: OnboardingViewModel()
    )
}
