//
//  BlockingService.swift
//  HeartLock
//
//  Manages app-blocking via ManagedSettings, reading the user's
//  FamilyActivitySelection from AppGroupStore and applying or removing shields.
//

import Foundation
import ManagedSettings
import FamilyControls

@MainActor
final class BlockingService: ObservableObject {
    static let shared = BlockingService()
    private let store = ManagedSettingsStore()

    func lock() {
        guard let data = AppGroupStore.shared.blockedAppsData,
              let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else { return }
        store.shield.applications = selection.applicationTokens
        store.shield.applicationCategories = .specific(selection.categoryTokens)
        AppGroupStore.shared.isLocked = true
    }

    func unlock() {
        store.shield.applications = nil
        store.shield.applicationCategories = nil
        AppGroupStore.shared.isLocked = false
        AppGroupStore.shared.lastUnlockDate = Date()
        updateStreak()
    }

    private func updateStreak() {
        let calendar = Calendar.current
        if let lastDate = AppGroupStore.shared.lastUnlockDate,
           calendar.isDateInYesterday(lastDate) || calendar.isDateInToday(lastDate) {
            // only increment if not already unlocked today
            if !calendar.isDateInToday(lastDate) {
                AppGroupStore.shared.streakCount += 1
            }
        } else {
            AppGroupStore.shared.streakCount = 1
        }
    }

    var isAuthorized: Bool {
        AuthorizationCenter.shared.authorizationStatus == .approved
    }
}
