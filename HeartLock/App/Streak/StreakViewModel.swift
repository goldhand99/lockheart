//
//  StreakViewModel.swift
//  HeartLock
//
//  Manages streak statistics: current streak, best streak, calendar data,
//  and total unlock days.
//

import SwiftUI
import Combine

@MainActor
final class StreakViewModel: ObservableObject {

    // MARK: - Published State

    @Published var currentStreak: Int = 0
    @Published var bestStreak: Int = 0
    @Published var totalDays: Int = 0
    @Published var calendarDays: [CalendarDay] = []

    // MARK: - Types

    struct CalendarDay: Identifiable {
        let id = UUID()
        let date: Date
        let didUnlock: Bool
        let dayNumber: Int
    }

    // MARK: - Dependencies

    private let appGroupStore = AppGroupStore.shared

    // MARK: - Init

    init() {
        refreshData()
    }

    // MARK: - Public

    /// Reloads all streak data from stores.
    func refreshData() {
        currentStreak = appGroupStore.streakCount
        bestStreak = max(currentStreak, loadBestStreak())
        saveBestStreakIfNeeded()
        buildCalendarDays()
    }

    // MARK: - Private

    private func loadBestStreak() -> Int {
        UserDefaults.standard.integer(forKey: "heartlock.bestStreak")
    }

    private func saveBestStreakIfNeeded() {
        if currentStreak > loadBestStreak() {
            UserDefaults.standard.set(currentStreak, forKey: "heartlock.bestStreak")
            bestStreak = currentStreak
        }
    }

    /// Builds a simple 30-day calendar grid showing which days had unlocks.
    private func buildCalendarDays() {
        let calendar = Calendar.current
        let today = Date()
        var days: [CalendarDay] = []

        for offset in (0..<30).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let dayNumber = calendar.component(.day, from: date)

            // Determine if the user unlocked on this day.
            // For days within the current streak, mark as unlocked.
            let daysAgo = offset
            let didUnlock = daysAgo < currentStreak

            days.append(CalendarDay(
                date: date,
                didUnlock: didUnlock,
                dayNumber: dayNumber
            ))
        }

        calendarDays = days
        totalDays = days.filter(\.didUnlock).count
    }
}
