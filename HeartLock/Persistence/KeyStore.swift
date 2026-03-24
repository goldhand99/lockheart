//
//  KeyStore.swift
//  HeartLock
//
//  Static constants for all UserDefaults keys used across the app.
//

import Foundation

/// Central registry of every `UserDefaults` key used by `UserDefaultsStore`
/// and `AppGroupStore`, preventing typos and duplication.
enum KeyStore {

    // MARK: - UserDefaultsStore Keys (standard defaults)

    static let userName             = "heartlock.userName"
    static let partnerName          = "heartlock.partnerName"
    static let partnerPhone         = "heartlock.partnerPhone"
    static let partnerCode          = "heartlock.partnerCode"
    static let hasCompletedOnboarding = "heartlock.hasCompletedOnboarding"
    static let userId               = "heartlock.userId"

    // MARK: - AppGroupStore Keys (shared App Group defaults)

    static let isLocked             = "heartlock.shared.isLocked"
    static let lastUnlockDate       = "heartlock.shared.lastUnlockDate"
    static let blockedAppsData      = "heartlock.shared.blockedAppsData"
    static let streakCount          = "heartlock.shared.streakCount"
    static let sharedPartnerName    = "heartlock.shared.partnerName"
    static let sharedPartnerPhone   = "heartlock.shared.partnerPhone"
}
