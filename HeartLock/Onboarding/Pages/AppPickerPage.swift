//
//  AppPickerPage.swift
//  HeartLock
//
//  Onboarding page that presents Apple's FamilyActivityPicker so the user
//  can choose which apps to block each morning.
//

import SwiftUI
import FamilyControls

struct AppPickerPage: View {

    @ObservedObject var coordinator: OnboardingCoordinator
    @ObservedObject var viewModel: OnboardingViewModel

    /// True when the user has selected at least one app or category.
    private var hasSelection: Bool {
        !viewModel.familyActivitySelection.applicationTokens.isEmpty ||
        !viewModel.familyActivitySelection.categoryTokens.isEmpty
    }

    var body: some View {
        OnboardingPageContainerView(
            page: .appPicker,
            coordinator: coordinator,
            canAdvance: hasSelection,
            onNext: {
                saveSelection()
                coordinator.advance()
            }
        ) {
            VStack(spacing: 20) {
                // Explanation
                VStack(spacing: 10) {
                    Text("Which apps should HeartLock block?")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Pick the apps that distract you most. They will be locked every morning until you reach out to your partner.")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.55))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 8)
                .padding(.top, 8)

                // Apple's built-in family activity picker
                FamilyActivityPicker(selection: $viewModel.familyActivitySelection)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 4)

                // Selection summary
                if hasSelection {
                    let appCount = viewModel.familyActivitySelection.applicationTokens.count
                    let catCount = viewModel.familyActivitySelection.categoryTokens.count
                    Text("\(appCount) app\(appCount == 1 ? "" : "s") and \(catCount) categor\(catCount == 1 ? "y" : "ies") selected")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(HeartColors.heartPink)
                }
            }
        }
    }

    // MARK: - Persistence

    private func saveSelection() {
        if let data = try? JSONEncoder().encode(viewModel.familyActivitySelection) {
            AppGroupStore.shared.blockedAppsData = data
        }
    }
}

#Preview {
    AppPickerPage(
        coordinator: OnboardingCoordinator(),
        viewModel: OnboardingViewModel()
    )
}
