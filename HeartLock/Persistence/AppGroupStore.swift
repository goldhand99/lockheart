//
//  AppGroupStore.swift
//  HeartLock
//
//  Shared persistence layer using App Group UserDefaults so that both the
//  main app and the DeviceActivity extension can read/write the same data.
//

import Foundation
import Combine

/// Observable store backed by the `group.com.heartlock.shared` App Group
/// `UserDefaults` suite.
///
/// Access via `AppGroupStore.shared`.
final class AppGroupStore: ObservableObject {

    static let shared = AppGroupStore()

    /// The App Group suite name shared between the main app and extensions.
    static let suiteName = "group.com.heartlock.shared"

    /// The shared `UserDefaults` instance for the App Group.
    static let suite: UserDefaults = {
        guard let defaults = UserDefaults(suiteName: AppGroupStore.suiteName) else {
            fatalError("AppGroupStore: Unable to create UserDefaults for suite \"\(suiteName)\". Ensure the App Group is configured in your entitlements.")
        }
        return defaults
    }()

    // MARK: - Stored Properties

    @UserDefault(key: KeyStore.isLocked, defaultValue: false, store: suite)
    var isLocked: Bool {
        didSet { objectWillChange.send() }
    }

    @UserDefault(key: KeyStore.lastUnlockDate, defaultValue: nil, store: suite)
    var lastUnlockDate: Date? {
        didSet { objectWillChange.send() }
    }

    @UserDefault(key: KeyStore.blockedAppsData, defaultValue: nil, store: suite)
    var blockedAppsData: Data? {
        didSet { objectWillChange.send() }
    }

    @UserDefault(key: KeyStore.streakCount, defaultValue: 0, store: suite)
    var streakCount: Int {
        didSet { objectWillChange.send() }
    }

    @UserDefault(key: KeyStore.sharedPartnerName, defaultValue: "", store: suite)
    var partnerName: String {
        didSet { objectWillChange.send() }
    }

    @UserDefault(key: KeyStore.sharedPartnerPhone, defaultValue: "", store: suite)
    var partnerPhone: String {
        didSet { objectWillChange.send() }
    }

    // MARK: - Init

    private init() {}

    // MARK: - Convenience

    /// Resets all shared values to their defaults.
    func reset() {
        isLocked = false
        lastUnlockDate = nil
        blockedAppsData = nil
        streakCount = 0
        partnerName = ""
        partnerPhone = ""
    }
}
