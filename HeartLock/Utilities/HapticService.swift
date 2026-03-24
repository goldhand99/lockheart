//
//  HapticService.swift
//  HeartLock
//
//  Lightweight singleton for triggering haptic feedback.
//

import UIKit

/// Provides convenient methods for common haptic patterns.
///
/// Usage: `HapticService.shared.lightTap()`
final class HapticService {

    static let shared = HapticService()

    // Pre-created generators for performance (they are reusable).
    private let lightGenerator  = UIImpactFeedbackGenerator(style: .light)
    private let mediumGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let heavyGenerator  = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationGenerator = UINotificationFeedbackGenerator()
    private let selectionGenerator    = UISelectionFeedbackGenerator()

    private init() {
        // Prepare generators so first trigger has minimal latency.
        lightGenerator.prepare()
        mediumGenerator.prepare()
        heavyGenerator.prepare()
        notificationGenerator.prepare()
        selectionGenerator.prepare()
    }

    // MARK: - Impact

    func lightTap() {
        lightGenerator.impactOccurred()
        lightGenerator.prepare()
    }

    func mediumTap() {
        mediumGenerator.impactOccurred()
        mediumGenerator.prepare()
    }

    func heavyTap() {
        heavyGenerator.impactOccurred()
        heavyGenerator.prepare()
    }

    // MARK: - Notification

    func success() {
        notificationGenerator.notificationOccurred(.success)
        notificationGenerator.prepare()
    }

    func error() {
        notificationGenerator.notificationOccurred(.error)
        notificationGenerator.prepare()
    }

    // MARK: - Selection

    func selection() {
        selectionGenerator.selectionChanged()
        selectionGenerator.prepare()
    }
}
