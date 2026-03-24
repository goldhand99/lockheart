//
//  Color+Hex.swift
//  HeartLock
//
//  Convenience initialiser for creating a SwiftUI Color from a hex string.
//

import SwiftUI

extension Color {

    /// Creates a `Color` from a hex string.
    ///
    /// Supported formats: `"#RRGGBB"`, `"#RRGGBBAA"`, `"RRGGBB"`, `"RRGGBBAA"`.
    ///
    /// ```swift
    /// Color(hex: "#E63946")
    /// Color(hex: "FF6B9D")
    /// Color(hex: "#C77DFFCC") // with alpha
    /// ```
    init(hex: String) {
        let sanitized = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        var hexValue: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&hexValue)

        let r, g, b, a: Double

        switch sanitized.count {
        case 6: // RRGGBB
            r = Double((hexValue >> 16) & 0xFF) / 255.0
            g = Double((hexValue >> 8)  & 0xFF) / 255.0
            b = Double( hexValue        & 0xFF) / 255.0
            a = 1.0
        case 8: // RRGGBBAA
            r = Double((hexValue >> 24) & 0xFF) / 255.0
            g = Double((hexValue >> 16) & 0xFF) / 255.0
            b = Double((hexValue >> 8)  & 0xFF) / 255.0
            a = Double( hexValue        & 0xFF) / 255.0
        default:
            r = 0; g = 0; b = 0; a = 1
        }

        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}
