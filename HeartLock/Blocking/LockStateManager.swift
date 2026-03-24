//
//  LockStateManager.swift
//  HeartLock
//
//  Publishes the current lock state by periodically reading from AppGroupStore.
//  Views observe this object to reflect real-time lock/unlock status.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class LockStateManager: ObservableObject {

    // MARK: - Published State

    @Published private(set) var isLocked: Bool = false
    @Published private(set) var partnerLocked: Bool = false
    @Published private(set) var streakCount: Int = 0
    @Published private(set) var partnerName: String = ""

    // MARK: - Private

    private var refreshTimer: Timer?
    private var cancellables = Set<AnyCancellable>()

    /// How often (in seconds) the manager polls AppGroupStore.
    private let refreshInterval: TimeInterval = 2.0

    // MARK: - Init

    init() {
        checkLockState()
        startPeriodicRefresh()
    }

    deinit {
        refreshTimer?.invalidate()
    }

    // MARK: - Public

    /// Reads the latest values from the shared AppGroupStore.
    func checkLockState() {
        let store = AppGroupStore.shared
        isLocked = store.isLocked
        streakCount = store.streakCount
        partnerName = store.partnerName
    }

    /// Unlocks the device by clearing shields with a smooth animation.
    func performUnlock() {
        withAnimation(.easeInOut(duration: 0.35)) {
            BlockingService.shared.unlock()
            checkLockState()
        }
    }

    /// Updates whether the partner's device is currently locked.
    ///
    /// Typically called from a Firestore listener in the view layer.
    func setPartnerLocked(_ locked: Bool) {
        partnerLocked = locked
    }

    // MARK: - Private

    private func startPeriodicRefresh() {
        refreshTimer = Timer.scheduledTimer(
            withTimeInterval: refreshInterval,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.checkLockState()
            }
        }
    }
}
