//
//  NotificationService.swift
//  HeartLock
//
//  Handles local notification scheduling, permission requests,
//  and Firebase Cloud Messaging token management.
//

import Foundation
import UserNotifications
import FirebaseMessaging

final class NotificationService: NSObject, ObservableObject {

    static let shared = NotificationService()

    // MARK: - Published

    @Published private(set) var isAuthorized: Bool = false

    // MARK: - Init

    private override init() {
        super.init()
    }

    // MARK: - Permissions

    /// Requests notification authorization from the user.
    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            await MainActor.run { isAuthorized = granted }
            return granted
        } catch {
            print("[NotificationService] Permission request failed: \(error.localizedDescription)")
            return false
        }
    }

    /// Checks the current authorization status and updates `isAuthorized`.
    func refreshAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        let authorized = settings.authorizationStatus == .authorized
        await MainActor.run { isAuthorized = authorized }
    }

    // MARK: - Local Notifications

    /// Schedules the daily "good morning" lock reminder.
    ///
    /// Fires every day at the specified hour/minute (default 7:00 AM).
    func scheduleMorningReminder(partnerName: String, hour: Int = 7, minute: Int = 0) {
        let content = UNMutableNotificationContent()
        content.title = "Good morning!"
        content.body = "Your phone is locked until you message \(partnerName) \u{2764}\u{FE0F}"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "com.heartlock.morning-reminder",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("[NotificationService] Failed to schedule morning reminder: \(error.localizedDescription)")
            }
        }
    }

    /// Removes the daily morning reminder.
    func cancelMorningReminder() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["com.heartlock.morning-reminder"])
    }

    // MARK: - FCM Token

    /// Retrieves the current FCM registration token.
    func currentFCMToken() async -> String? {
        do {
            return try await Messaging.messaging().token()
        } catch {
            print("[NotificationService] FCM token fetch failed: \(error.localizedDescription)")
            return nil
        }
    }

    /// Fetches the FCM token and persists it to Firestore for the given user.
    func syncFCMToken(forUserId userId: String) async {
        guard let token = await currentFCMToken() else { return }
        do {
            try await FirestoreService.shared.updateFCMToken(userId: userId, token: token)
        } catch {
            print("[NotificationService] Failed to sync FCM token: \(error.localizedDescription)")
        }
    }
}
