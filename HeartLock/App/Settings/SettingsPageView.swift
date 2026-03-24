//
//  SettingsPageView.swift
//  HeartLock
//
//  Settings screen with sections for blocked apps, partner info,
//  notification preferences, and about. Dark themed with card sections.
//

import SwiftUI
import FamilyControls

struct SettingsPageView: View {

    @EnvironmentObject private var coordinator: SettingsCoordinator
    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Blocked Apps Section
                    settingsSection(title: "Blocked Apps") {
                        VStack(spacing: 12) {
                            Text("Choose which apps to lock until you message your partner.")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.6))
                                .frame(maxWidth: .infinity, alignment: .leading)

                            Button {
                                viewModel.showFamilyActivityPicker = true
                            } label: {
                                HStack {
                                    Image(systemName: "apps.iphone")
                                        .foregroundColor(HeartColors.heartPink)
                                    Text("Manage Blocked Apps")
                                        .foregroundColor(.white)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white.opacity(0.3))
                                }
                                .padding(.vertical, 8)
                            }
                        }
                    }

                    // MARK: - Partner Info Section
                    settingsSection(title: "Partner Info") {
                        VStack(spacing: 16) {
                            settingsTextField(
                                label: "Partner Name",
                                text: $viewModel.partnerName
                            )

                            settingsTextField(
                                label: "Partner Phone",
                                text: $viewModel.partnerPhone
                            )

                            Button {
                                viewModel.updatePartnerInfo()
                                HapticService.shared.success()
                            } label: {
                                Text("Save Changes")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(HeartColors.heartRed)
                                    .cornerRadius(12)
                            }
                        }
                    }

                    // MARK: - Notifications Section
                    settingsSection(title: "Notifications") {
                        Toggle(isOn: Binding(
                            get: { viewModel.notificationsEnabled },
                            set: { viewModel.toggleNotifications($0) }
                        )) {
                            HStack {
                                Image(systemName: "bell.fill")
                                    .foregroundColor(HeartColors.heartGold)
                                Text("Daily Reminders")
                                    .foregroundColor(.white)
                            }
                        }
                        .tint(HeartColors.heartPink)
                    }

                    // MARK: - About Section
                    settingsSection(title: "About") {
                        VStack(spacing: 12) {
                            aboutRow(label: "Version", value: appVersion)
                            aboutRow(label: "Build", value: buildNumber)

                            HStack {
                                Image(systemName: "heart.fill")
                                    .foregroundColor(HeartColors.heartRed)
                                Text("Made with love")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 8)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .background(HeartColors.background.ignoresSafeArea())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .familyActivityPicker(
                isPresented: $viewModel.showFamilyActivityPicker,
                selection: $viewModel.familyActivitySelection
            )
            .onChange(of: viewModel.familyActivitySelection) { _ in
                viewModel.updateBlockedApps()
            }
        }
    }

    // MARK: - Reusable Components

    private func settingsSection<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            VStack(spacing: 0) {
                content()
            }
            .padding(16)
            .background(HeartColors.cardBg)
            .cornerRadius(16)
        }
    }

    private func settingsTextField(label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.5))

            TextField(label, text: text)
                .font(.body)
                .foregroundColor(.white)
                .padding(12)
                .background(HeartColors.background)
                .cornerRadius(10)
        }
    }

    private func aboutRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.6))
            Spacer()
            Text(value)
                .font(.subheadline)
                .foregroundColor(.white)
        }
    }

    // MARK: - App Info

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
}
