//
//  OnboardingCoordinator.swift
//  HeartLock
//
//  Manages navigation through the onboarding flow, built on top of
//  NavigationFlowCoordinator.
//

import SwiftUI
import Combine

/// Coordinates the onboarding page sequence, exposing the current page and
/// providing advance / go-back helpers.
@MainActor
final class OnboardingCoordinator: ObservableObject {

    // MARK: - Published State

    @Published var currentPage: OnboardingPage = .welcome

    // MARK: - Underlying Coordinator

    /// The general-purpose navigation coordinator used elsewhere in the app.
    let flowCoordinator = NavigationFlowCoordinator()

    // MARK: - Navigation

    /// Advance to the next onboarding page. Returns `true` if there was a page
    /// to advance to.
    @discardableResult
    func advance() -> Bool {
        guard let next = currentPage.next else { return false }
        currentPage = next
        return true
    }

    /// Go back to the previous onboarding page. Returns `true` if there was a
    /// page to return to.
    @discardableResult
    func goBack() -> Bool {
        guard let previous = currentPage.previous else { return false }
        currentPage = previous
        return true
    }

    /// Jump directly to a specific page.
    func navigate(to page: OnboardingPage) {
        currentPage = page
    }

    /// Whether the user is on the very first page.
    var isFirstPage: Bool { currentPage == .welcome }

    /// Whether the user is on the very last page.
    var isLastPage: Bool { currentPage == .partnerSetup }

    /// Fractional progress through the flow (0...1).
    var progress: Double {
        guard OnboardingPage.count > 1 else { return 1 }
        return Double(currentPage.index) / Double(OnboardingPage.count - 1)
    }
}
