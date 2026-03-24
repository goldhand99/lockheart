//
//  StreakPageView.swift
//  HeartLock
//
//  Displays streak statistics: current streak with fire animation,
//  calendar grid of past unlock days, best streak, and total days.
//  Dark themed with gold accents.
//

import SwiftUI

struct StreakPageView: View {

    @EnvironmentObject private var coordinator: StreakCoordinator
    @StateObject private var viewModel = StreakViewModel()

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // MARK: - Current Streak Hero
                currentStreakCard

                // MARK: - Stats Row
                HStack(spacing: 16) {
                    statCard(title: "Best Streak", value: "\(viewModel.bestStreak)", icon: "trophy.fill")
                    statCard(title: "Total Days", value: "\(viewModel.totalDays)", icon: "calendar")
                }
                .padding(.horizontal, 20)

                // MARK: - Calendar Grid
                calendarSection
            }
            .padding(.vertical, 20)
        }
        .background(HeartColors.background.ignoresSafeArea())
        .onAppear {
            viewModel.refreshData()
        }
    }

    // MARK: - Current Streak Card

    private var currentStreakCard: some View {
        VStack(spacing: 12) {
            // Animated flame
            Image(systemName: "flame.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .foregroundStyle(
                    LinearGradient(
                        colors: [HeartColors.heartGold, HeartColors.heartRed],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
                .shadow(color: HeartColors.heartGold.opacity(0.6), radius: 16)
                .heartbeat(minScale: 0.9, maxScale: 1.1)

            Text("\(viewModel.currentStreak)")
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .foregroundColor(HeartColors.heartGold)

            Text("Day Streak")
                .font(.title3)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(HeartColors.cardBg)
        .cornerRadius(24)
        .padding(.horizontal, 20)
    }

    // MARK: - Stat Card

    private func statCard(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(HeartColors.heartGold)

            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(HeartColors.cardBg)
        .cornerRadius(16)
    }

    // MARK: - Calendar Section

    private var calendarSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Last 30 Days")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 20)

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(viewModel.calendarDays) { day in
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(day.didUnlock ? HeartColors.heartGold.opacity(0.8) : HeartColors.cardBg)
                            .frame(height: 36)

                        Text("\(day.dayNumber)")
                            .font(.caption2.bold())
                            .foregroundColor(day.didUnlock ? HeartColors.background : .white.opacity(0.4))
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
}
