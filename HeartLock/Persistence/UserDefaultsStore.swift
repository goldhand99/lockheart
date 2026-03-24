//
//  UserDefaultsStore.swift
//  HeartLock
//
//  Singleton that persists user-level settings in standard UserDefaults.
//

import Foundation
import Combine

/// Observable store for user-level preferences backed by standard `UserDefaults`.
///
/// Access via `UserDefaultsStore.shared`.
final class UserDefaultsStore: ObservableObject {

    static let shared = UserDefaultsStore()

    // MARK: - Stored Properties

    @UserDefault(key: KeyStore.userName, defaultValue: "")
    var userName: String {
        didSet { objectWillChange.send() }
    }

    @UserDefault(key: KeyStore.partnerName, defaultValue: "")
    var partnerName: String {
        didSet { objectWillChange.send() }
    }

    @UserDefault(key: KeyStore.partnerPhone, defaultValue: "")
    var partnerPhone: String {
        didSet { objectWillChange.send() }
    }

    @UserDefault(key: KeyStore.partnerCode, defaultValue: "")
    var partnerCode: String {
        didSet { objectWillChange.send() }
    }

    @UserDefault(key: KeyStore.hasCompletedOnboarding, defaultValue: false)
    var hasCompletedOnboarding: Bool {
        didSet { objectWillChange.send() }
    }

    @UserDefault(key: KeyStore.userId, defaultValue: nil)
    var userId: String? {
        didSet { objectWillChange.send() }
    }

    // MARK: - Init

    private init() {}

    // MARK: - Convenience

    /// Resets all values to their defaults (useful for sign-out).
    func reset() {
        userName = ""
        partnerName = ""
        partnerPhone = ""
        partnerCode = ""
        hasCompletedOnboarding = false
        userId = nil
    }
}
