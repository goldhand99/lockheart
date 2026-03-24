//
//  MainAppCoordinatorView.swift
//  HeartLock
//
//  TabView hosting the three main sections: Home, Streak, and Settings.
//  Dark themed tab bar with HeartColors accents.
//

import SwiftUI

struct MainAppCoordinatorView: View {

    @StateObject private var coordinator = MainAppCoordinator()

    init() {
        // Dark tab bar appearance
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(HeartColors.background)

        let normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.gray
        ]
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(HeartColors.heartPink)
        ]

        appearance.stackedLayoutAppearance.normal.iconColor = .gray
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(HeartColors.heartPink)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalAttributes
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttributes

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            HomePageView()
                .environmentObject(coordinator.homeCoordinator)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            StreakPageView()
                .environmentObject(coordinator.streakCoordinator)
                .tabItem {
                    Label("Streak", systemImage: "flame.fill")
                }
                .tag(1)

            SettingsPageView()
                .environmentObject(coordinator.settingsCoordinator)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .environmentObject(coordinator)
    }
}
