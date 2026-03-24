//
//  AppViewModel.swift
//  HeartLock
//
//  Drives top-level app state: splash visibility, onboarding status,
//  and initial service setup.
//

import SwiftUI
import Combine

@MainActor
final class AppViewModel: ObservableObject {

    // MARK: - Published State

    @Published var showSplash: Bool = true
    @Published var isReady: Bool = false

    // MARK: - Dependencies

    private let defaults = UserDefaultsStore.shared

    // MARK: - Computed

    var hasCompletedOnboarding: Bool {
        defaults.hasCompletedOnboarding
    }

    // MARK: - Init

    init() {
        initialize()
    }

    // MARK: - Setup

    /// Checks auth status, warms up services, and schedules splash dismissal.
    func initialize() {
        // Warm up singletons so first interactions are snappy.
        _ = BlockingService.shared
        _ = LockStateManager()

        isReady = true

        // Dismiss splash after 2 seconds.
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            withAnimation(.easeOut(duration: 0.4)) {
                showSplash = false
            }
        }
    }
}
