//
//  DeviceActivityMonitorExtension.swift
//  HeartLock
//
//  DeviceActivityMonitor subclass that runs in the extension process.
//  Re-applies app shields at the start of each daily interval.
//

import DeviceActivity
import ManagedSettings
import FamilyControls
import Foundation

class HeartLockMonitor: DeviceActivityMonitor {
    let store = ManagedSettingsStore()

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // New day — re-apply lock
        let groupDefaults = UserDefaults(suiteName: "group.com.heartlock.shared")
        guard let data = groupDefaults?.data(forKey: "blockedAppsData"),
              let selection = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data) else { return }
        store.shield.applications = selection.applicationTokens
        store.shield.applicationCategories = .specific(selection.categoryTokens)
        groupDefaults?.set(true, forKey: "isLocked")
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
    }
}
