//
//  DeviceActivityService.swift
//  HeartLock
//
//  Manages DeviceActivityCenter scheduling so that the companion
//  DeviceActivity extension can re-apply shields at the start of each day.
//

import Foundation
import DeviceActivity

/// Schedules and stops daily device-activity monitoring.
final class DeviceActivityService {

    static let shared = DeviceActivityService()

    private let center = DeviceActivityCenter()

    /// The activity name shared between the app and the extension.
    static let dailyActivity = DeviceActivityName("com.heartlock.daily")

    // MARK: - Public

    /// Schedules a repeating daily monitor from midnight to 23:59.
    ///
    /// The paired `HeartLockMonitor` extension will receive
    /// `intervalDidStart` at midnight each day, re-applying the shield.
    func startDailyMonitoring() {
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )

        do {
            try center.startMonitoring(
                Self.dailyActivity,
                during: schedule
            )
        } catch {
            print("[DeviceActivityService] Failed to start monitoring: \(error.localizedDescription)")
        }
    }

    /// Stops all device-activity monitoring managed by HeartLock.
    func stopMonitoring() {
        center.stopMonitoring([Self.dailyActivity])
    }

    // MARK: - Init

    private init() {}
}
