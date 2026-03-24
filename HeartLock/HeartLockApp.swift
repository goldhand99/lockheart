//
//  HeartLockApp.swift
//  HeartLock
//
//  Main entry point for the HeartLock app.
//  Initializes Firebase and drives the root view hierarchy.
//

import SwiftUI
import FirebaseCore

@main
struct HeartLockApp: App {

    @StateObject private var appViewModel = AppViewModel()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(appViewModel)
                .preferredColorScheme(.dark)
        }
    }
}
