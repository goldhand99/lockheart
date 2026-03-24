//
//  HomeViewModel.swift
//  HeartLock
//
//  Manages home page state: lock status, message flow, streak count,
//  partner info, and the unlock verification sequence.
//

import SwiftUI
import Combine

@MainActor
final class HomeViewModel: ObservableObject {

    // MARK: - Published State

    @Published var isLocked: Bool = true
    @Published var hasSentMessage: Bool = false
    @Published var isVerifying: Bool = false
    @Published var streakCount: Int = 0
    @Published var partnerName: String = ""
    @Published var partnerPhone: String = ""
    @Published var partnerStatus: String = "Waiting..."

    // MARK: - Dependencies

    private let lockStateManager: LockStateManager
    private let defaults = UserDefaultsStore.shared
    private let appGroupStore = AppGroupStore.shared
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init

    init(lockStateManager: LockStateManager = LockStateManager()) {
        self.lockStateManager = lockStateManager
        bindState()
        refreshState()
    }

    // MARK: - Public Methods

    /// Opens the SMS compose screen for the partner's phone number.
    func sendMessage() {
        guard !partnerPhone.isEmpty else { return }
        let cleaned = partnerPhone.replacingOccurrences(of: " ", with: "")
        guard let url = URL(string: "sms:\(cleaned)") else { return }

        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
            hasSentMessage = true
        }
    }

    /// Called when the user returns from sending a message.
    /// Triggers the verification and unlock flow with a 3-second delay.
    func confirmMessageSent() {
        guard hasSentMessage, !isVerifying else { return }
        isVerifying = true
        HapticService.shared.mediumTap()

        Task {
            // Simulate verification delay
            try? await Task.sleep(nanoseconds: 3_000_000_000)

            lockStateManager.performUnlock()
            HapticService.shared.success()

            // Record unlock in Firestore
            if let userId = defaults.userId {
                try? await FirestoreService.shared.updateLockStatus(
                    userId: userId,
                    unlockedAt: Date()
                )
            }

            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                isVerifying = false
                refreshState()
            }
        }
    }

    /// Refreshes all state from underlying stores.
    func refreshState() {
        lockStateManager.checkLockState()
        isLocked = lockStateManager.isLocked
        streakCount = lockStateManager.streakCount
        partnerName = defaults.partnerName.isEmpty ? "Partner" : defaults.partnerName
        partnerPhone = defaults.partnerPhone

        if lockStateManager.partnerLocked {
            partnerStatus = "\(partnerName) is still locked"
        } else {
            partnerStatus = "\(partnerName) has unlocked today"
        }
    }

    // MARK: - Private

    private func bindState() {
        lockStateManager.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshState()
            }
            .store(in: &cancellables)
    }
}
