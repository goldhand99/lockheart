//
//  SettingsViewModel.swift
//  HeartLock
//
//  Manages settings state: blocked apps, partner info, and notification preferences.
//

import SwiftUI
import FamilyControls
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {

    // MARK: - Published State

    @Published var partnerName: String = ""
    @Published var partnerPhone: String = ""
    @Published var notificationsEnabled: Bool = true
    @Published var showFamilyActivityPicker: Bool = false
    @Published var familyActivitySelection = FamilyActivitySelection()

    // MARK: - Dependencies

    private let defaults = UserDefaultsStore.shared
    private let appGroupStore = AppGroupStore.shared

    // MARK: - Init

    init() {
        loadSettings()
    }

    // MARK: - Public Methods

    /// Loads current settings from stores.
    func loadSettings() {
        partnerName = defaults.partnerName
        partnerPhone = defaults.partnerPhone
        notificationsEnabled = UserDefaults.standard.bool(forKey: "heartlock.notificationsEnabled")

        // Load existing selection if available
        if let data = appGroupStore.blockedAppsData,
           let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) {
            familyActivitySelection = selection
        }
    }

    /// Saves updated partner info to stores.
    func updatePartnerInfo() {
        defaults.partnerName = partnerName
        defaults.partnerPhone = partnerPhone
        appGroupStore.partnerName = partnerName
        appGroupStore.partnerPhone = partnerPhone

        // Sync to Firestore if logged in
        if let userId = defaults.userId {
            Task {
                try? await FirestoreService.shared.createUser(
                    userId: userId,
                    name: defaults.userName,
                    partnerCode: defaults.partnerCode,
                    fcmToken: nil
                )
            }
        }
    }

    /// Updates the blocked apps selection and re-applies shields.
    func updateBlockedApps() {
        guard let data = try? JSONEncoder().encode(familyActivitySelection) else { return }
        appGroupStore.blockedAppsData = data

        // Re-apply shields if currently locked
        if appGroupStore.isLocked {
            BlockingService.shared.lock()
        }
    }

    /// Toggles notification preferences.
    func toggleNotifications(_ enabled: Bool) {
        notificationsEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: "heartlock.notificationsEnabled")
    }
}
