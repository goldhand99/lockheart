//
//  View+ReadSize.swift
//  HeartLock
//
//  View extension for reading a view's rendered size via GeometryReader.
//

import SwiftUI

extension View {

    /// Reads the size of the view and reports changes via the `onChange` closure.
    ///
    /// The measurement is performed with a `GeometryReader` placed in the
    /// background so it does not affect layout.
    ///
    /// ```swift
    /// Text("Hello")
    ///     .readSize { size in
    ///         print(size.width, size.height)
    ///     }
    /// ```
    func readSize(onChange: @escaping (CGSize) -> Void) -> some View {
        background(
            GeometryReader { geometry in
                Color.clear
                    .preference(key: SizePreferenceKey.self, value: geometry.size)
            }
        )
        .onPreferenceChange(SizePreferenceKey.self, perform: onChange)
    }
}

// MARK: - Preference Key

private struct SizePreferenceKey: PreferenceKey {
    static var defaultValue: CGSize = .zero

    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}
