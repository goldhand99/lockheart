//
//  AsyncButton.swift
//  HeartLock
//
//  A button that displays a spinner while its async action is in flight.
//

import SwiftUI

/// A button that executes an `async throws` closure and shows a
/// `ProgressView` spinner until the work completes.
///
/// The button automatically disables itself during execution to prevent
/// duplicate taps.
struct AsyncButton<Label: View>: View {

    // MARK: - Properties

    private let action: () async throws -> Void
    private let label: () -> Label

    @State private var isLoading = false
    @State private var error: Error?

    // MARK: - Init (custom label)

    /// Creates an `AsyncButton` with a fully custom label.
    init(
        action: @escaping () async throws -> Void,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.action = action
        self.label = label
    }

    // MARK: - Body

    var body: some View {
        Button {
            guard !isLoading else { return }
            isLoading = true
            Task {
                do {
                    try await action()
                } catch {
                    self.error = error
                }
                isLoading = false
            }
        } label: {
            ZStack {
                // Keep layout stable by preserving the label frame
                label()
                    .opacity(isLoading ? 0 : 1)

                if isLoading {
                    ProgressView()
                        .tint(.white)
                }
            }
        }
        .disabled(isLoading)
    }
}

// MARK: - Convenience init with title string

extension AsyncButton where Label == AsyncButtonDefaultLabel {

    /// Creates an `AsyncButton` with a plain text title and the standard
    /// HeartLock gradient background.
    init(
        _ title: String,
        action: @escaping () async throws -> Void
    ) {
        self.action = action
        self.label = {
            AsyncButtonDefaultLabel(title: title)
        }
    }
}

/// Default label used by the `AsyncButton(_ title:action:)` convenience
/// initialiser. Renders a gradient pill with white bold text.
struct AsyncButtonDefaultLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.headline)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [HeartColors.heartRed, HeartColors.heartPink],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: HeartColors.heartRed.opacity(0.4), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        HeartColors.background.ignoresSafeArea()

        VStack(spacing: 24) {
            AsyncButton("Continue") {
                try await Task.sleep(for: .seconds(2))
            }

            AsyncButton {
                try await Task.sleep(for: .seconds(2))
            } label: {
                HStack {
                    Image(systemName: "heart.fill")
                    Text("Custom Label")
                }
                .font(.headline.bold())
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [HeartColors.heartRed, HeartColors.heartPink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .padding()
    }
}
