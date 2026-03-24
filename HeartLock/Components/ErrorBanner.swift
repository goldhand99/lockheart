//
//  ErrorBanner.swift
//  HeartLock
//
//  A slide-in banner that displays an error message and auto-dismisses.
//

import SwiftUI

/// A banner that slides in from the top of the screen to present an error
/// message, then automatically dismisses itself after 3 seconds.
struct ErrorBanner: View {

    @Binding var error: String?

    @State private var isVisible = false

    var body: some View {
        VStack {
            if isVisible, let message = error {
                bannerContent(message)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onTapGesture { dismiss() }
            }

            Spacer()
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: isVisible)
        .onChange(of: error) { _, newValue in
            if newValue != nil {
                show()
            }
        }
        .onAppear {
            if error != nil { show() }
        }
    }

    // MARK: - Banner Content

    private func bannerContent(_ message: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title3)
                .foregroundColor(HeartColors.heartRed)

            Text(message)
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)
                .lineLimit(3)

            Spacer(minLength: 0)

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption.bold())
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(HeartColors.cardBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(HeartColors.heartRed.opacity(0.5), lineWidth: 1)
                )
                .shadow(color: HeartColors.heartRed.opacity(0.3), radius: 12, x: 0, y: 4)
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Helpers

    private func show() {
        withAnimation { isVisible = true }
        Task {
            try? await Task.sleep(for: .seconds(3))
            dismiss()
        }
    }

    private func dismiss() {
        withAnimation { isVisible = false }
        // Clear the binding after the animation completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            if !isVisible { error = nil }
        }
    }
}

// MARK: - Preview

#Preview {
    struct Demo: View {
        @State private var error: String? = "Unable to reach the server. Please try again."
        var body: some View {
            ZStack {
                HeartColors.background.ignoresSafeArea()
                ErrorBanner(error: $error)
            }
        }
    }
    return Demo()
}
