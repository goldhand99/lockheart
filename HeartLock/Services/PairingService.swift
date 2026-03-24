//
//  PairingService.swift
//  HeartLock
//
//  Manages the partner-pairing flow: generating pairing codes,
//  validating partner codes against Firestore, and linking two users.
//

import Foundation

@MainActor
final class PairingService: ObservableObject {

    static let shared = PairingService()

    // MARK: - Published

    @Published private(set) var isPairing: Bool = false
    @Published private(set) var pairingError: String?

    // MARK: - Private

    private let firestoreService = FirestoreService.shared

    private init() {}

    // MARK: - Code Generation

    /// Generates a random 6-character alphanumeric pairing code.
    func generatePairingCode() -> String {
        let characters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" // excludes ambiguous chars
        return String((0..<6).map { _ in characters.randomElement()! })
    }

    // MARK: - Pairing Flow

    /// Validates a partner code against Firestore and links the two users.
    ///
    /// - Parameters:
    ///   - code: The 6-character code entered by the user.
    ///   - currentUserId: The currently signed-in user's ID.
    /// - Returns: The partner's user ID if pairing succeeds, or `nil` on failure.
    @discardableResult
    func pairWithCode(_ code: String, currentUserId: String) async -> String? {
        isPairing = true
        pairingError = nil

        defer { isPairing = false }

        let trimmedCode = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        guard trimmedCode.count == 6 else {
            pairingError = "Pairing code must be 6 characters."
            return nil
        }

        do {
            // Look up the partner by their code
            guard let partnerId = try await firestoreService.findUser(byPartnerCode: trimmedCode) else {
                pairingError = "No user found with that code. Double-check and try again."
                return nil
            }

            // Prevent self-pairing
            guard partnerId != currentUserId else {
                pairingError = "You cannot pair with yourself."
                return nil
            }

            // Link both users in Firestore
            try await firestoreService.linkPartner(userId: currentUserId, partnerId: partnerId)

            return partnerId
        } catch {
            pairingError = "Pairing failed: \(error.localizedDescription)"
            return nil
        }
    }
}
