//
//  OnboardingPage.swift
//  HeartLock
//
//  Enum defining every step in the onboarding flow.
//

import Foundation

/// Represents each discrete page in the HeartLock onboarding sequence.
enum OnboardingPage: Int, CaseIterable, Identifiable {
    case welcome
    case name
    case permissions
    case appPicker
    case partnerSetup

    var id: Int { rawValue }

    /// Zero-based index of this page within the flow.
    var index: Int { rawValue }

    /// Total number of onboarding pages.
    static var count: Int { allCases.count }

    /// Short title shown in the page header.
    var title: String {
        switch self {
        case .welcome:      return "Welcome"
        case .name:         return "Your Name"
        case .permissions:  return "Permissions"
        case .appPicker:    return "Choose Apps"
        case .partnerSetup: return "Partner Setup"
        }
    }

    /// Explanatory subtitle for the page header.
    var subtitle: String {
        switch self {
        case .welcome:      return "Let's get started"
        case .name:         return "Tell us about you"
        case .permissions:  return "One quick step"
        case .appPicker:    return "Pick the apps to lock"
        case .partnerSetup: return "Connect with your person"
        }
    }

    /// The next page in the sequence, or `nil` if this is the last page.
    var next: OnboardingPage? {
        OnboardingPage(rawValue: rawValue + 1)
    }

    /// The previous page in the sequence, or `nil` if this is the first page.
    var previous: OnboardingPage? {
        OnboardingPage(rawValue: rawValue - 1)
    }
}
