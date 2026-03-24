//
//  FirestoreService.swift
//  HeartLock
//
//  Wraps Firebase Firestore operations for user profiles and daily lock records.
//
//  Firestore structure:
//    users/{userId}:  name, partnerCode, partnerId, partnerPhone, fcmToken
//    locks/{userId}/{YYYY-MM-DD}:  unlockedAt, partnerUnlockedAt
//

import Foundation
import FirebaseFirestore

final class FirestoreService {

    static let shared = FirestoreService()

    private let db = Firestore.firestore()

    private init() {}

    // MARK: - Date Formatting

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        return f
    }()

    private func todayKey() -> String {
        Self.dayFormatter.string(from: Date())
    }

    // MARK: - User Profile

    /// Creates (or overwrites) a user document in `users/{userId}`.
    func createUser(userId: String, name: String, partnerCode: String, fcmToken: String?) async throws {
        var fields: [String: Any] = [
            "name": name,
            "partnerCode": partnerCode,
            "partnerId": NSNull(),
            "partnerPhone": NSNull()
        ]
        if let token = fcmToken {
            fields["fcmToken"] = token
        }
        try await db.collection("users").document(userId).setData(fields, merge: true)
    }

    /// Updates the FCM token for push notifications.
    func updateFCMToken(userId: String, token: String) async throws {
        try await db.collection("users").document(userId).updateData([
            "fcmToken": token
        ])
    }

    // MARK: - Lock Status

    /// Records the current user's unlock timestamp for today.
    func updateLockStatus(userId: String, unlockedAt: Date) async throws {
        let dayKey = todayKey()
        let ref = db.collection("locks").document(userId)
            .collection("days").document(dayKey)

        try await ref.setData([
            "unlockedAt": Timestamp(date: unlockedAt)
        ], merge: true)
    }

    /// Records the partner's unlock timestamp on the current user's today record.
    func updatePartnerUnlockStatus(userId: String, partnerUnlockedAt: Date) async throws {
        let dayKey = todayKey()
        let ref = db.collection("locks").document(userId)
            .collection("days").document(dayKey)

        try await ref.setData([
            "partnerUnlockedAt": Timestamp(date: partnerUnlockedAt)
        ], merge: true)
    }

    // MARK: - Partner Listening

    /// Listens for changes on the partner's today lock document.
    ///
    /// Returns a `ListenerRegistration` that the caller should hold and
    /// remove when no longer needed.
    @discardableResult
    func listenForPartnerStatus(
        partnerId: String,
        onChange: @escaping (_ unlockedAt: Date?) -> Void
    ) -> ListenerRegistration {
        let dayKey = todayKey()
        let ref = db.collection("locks").document(partnerId)
            .collection("days").document(dayKey)

        return ref.addSnapshotListener { snapshot, error in
            guard let data = snapshot?.data(), error == nil else {
                onChange(nil)
                return
            }
            let timestamp = data["unlockedAt"] as? Timestamp
            onChange(timestamp?.dateValue())
        }
    }

    // MARK: - Pairing

    /// Links two users together by writing each other's `partnerId`.
    func linkPartner(userId: String, partnerId: String) async throws {
        let batch = db.batch()

        let userRef = db.collection("users").document(userId)
        let partnerRef = db.collection("users").document(partnerId)

        batch.updateData(["partnerId": partnerId], forDocument: userRef)
        batch.updateData(["partnerId": userId], forDocument: partnerRef)

        try await batch.commit()
    }

    /// Looks up a user document by `partnerCode` field.
    /// Returns the matching userId, or `nil` if not found.
    func findUser(byPartnerCode code: String) async throws -> String? {
        let snapshot = try await db.collection("users")
            .whereField("partnerCode", isEqualTo: code)
            .limit(to: 1)
            .getDocuments()

        return snapshot.documents.first?.documentID
    }
}
