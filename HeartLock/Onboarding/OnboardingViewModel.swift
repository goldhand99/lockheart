//
//  OnboardingViewModel.swift
//  HeartLock
//
//  View-model that holds all mutable state collected during onboarding and
//  coordinates persistence + Screen Time authorization.
//

import SwiftUI
import FamilyControls

@MainActor
final class OnboardingViewModel: ObservableObject {

    // MARK: - User Info

    @Published var userName: String = ""
    @Published var partnerName: String = ""
    @Published var partnerPhone: String = ""
    @Published var partnerCode: String = ""

    // MARK: - App Selection

    @Published var familyActivitySelection = FamilyActivitySelection()

    // MARK: - Authorization State

    @Published var isAuthorized: Bool = false
    @Published var isLoading: Bool = false
    @Published var error: String?

    // MARK: - Authorization

    /// Requests FamilyControls authorization via the system prompt.
    func requestAuthorization() async {
        isLoading = true
        error = nil
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
            if !isAuthorized {
                error = "Screen Time permission was not granted. Please try again."
            }
        } catch {
            self.error = error.localizedDescription
            isAuthorized = false
        }
        isLoading = false
    }

    // MARK: - Persistence

    /// Persists all collected data to UserDefaultsStore and AppGroupStore.
    func saveUserData() {
        let defaults = UserDefaultsStore.shared
        defaults.userName = userName
        defaults.partnerName = partnerName
        defaults.partnerPhone = partnerPhone
        defaults.partnerCode = partnerCode

        // Mirror partner info into the shared App Group store so the
        // DeviceActivity extension can access it.
        let shared = AppGroupStore.shared
        shared.partnerName = partnerName
        shared.partnerPhone = partnerPhone

        // Encode the selected apps for BlockingService.
        if let data = try? JSONEncoder().encode(familyActivitySelection) {
            shared.blockedAppsData = data
        }
    }

    /// Marks onboarding as complete and saves all data.
    func completeOnboarding() {
        saveUserData()
        UserDefaultsStore.shared.hasCompletedOnboarding = true
    }

    // MARK: - Pairing Code Generation

    /// Generates a random six-character alphanumeric pairing code.
    func generatePairingCode() -> String {
        let characters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        let code = String((0..<6).map { _ in characters.randomElement()! })
        partnerCode = code
        return code
    }
}
