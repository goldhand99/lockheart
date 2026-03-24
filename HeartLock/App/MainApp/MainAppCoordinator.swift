//
//  MainAppCoordinator.swift
//  HeartLock
//
//  Top-level coordinator managing tab selection and child coordinators
//  for the main authenticated app experience.
//

import SwiftUI

@MainActor
final class MainAppCoordinator: ObservableObject {

    // MARK: - Tab Selection

    @Published var selectedTab: Int = 0

    // MARK: - Child Coordinators

    let homeCoordinator = HomeCoordinator()
    let streakCoordinator = StreakCoordinator()
    let settingsCoordinator = SettingsCoordinator()
}
