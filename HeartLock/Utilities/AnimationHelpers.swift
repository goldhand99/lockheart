//
//  AnimationHelpers.swift
//  HeartLock
//
//  Reusable animation presets and view modifiers for HeartLock.
//

import SwiftUI

// MARK: - Animation Presets

extension Animation {

    /// A bouncy spring suitable for buttons and interactive elements.
    static let springBounce = Animation.spring(response: 0.35, dampingFraction: 0.6, blendDuration: 0)

    /// A gentle, looping pulse (scale up then back down).
    static let gentlePulse = Animation.easeInOut(duration: 1.2).repeatForever(autoreverses: true)

    /// A heartbeat-style animation: quick scale up, brief hold, scale down.
    static let heartbeat = Animation
        .spring(response: 0.25, dampingFraction: 0.4, blendDuration: 0)
        .repeatForever(autoreverses: true)
}

// MARK: - Heartbeat Modifier

/// Applies a looping heartbeat scale effect to any view.
struct HeartbeatModifier: ViewModifier {

    @State private var beating = false

    var minScale: CGFloat
    var maxScale: CGFloat

    init(minScale: CGFloat = 0.9, maxScale: CGFloat = 1.1) {
        self.minScale = minScale
        self.maxScale = maxScale
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(beating ? maxScale : minScale)
            .animation(.heartbeat, value: beating)
            .onAppear { beating = true }
    }
}

extension View {

    /// Applies a continuous heartbeat (scale pulse) animation.
    func heartbeat(minScale: CGFloat = 0.9, maxScale: CGFloat = 1.1) -> some View {
        modifier(HeartbeatModifier(minScale: minScale, maxScale: maxScale))
    }
}

// MARK: - Gentle Pulse Modifier

struct GentlePulseModifier: ViewModifier {

    @State private var pulsing = false

    var minOpacity: Double
    var maxOpacity: Double

    init(minOpacity: Double = 0.6, maxOpacity: Double = 1.0) {
        self.minOpacity = minOpacity
        self.maxOpacity = maxOpacity
    }

    func body(content: Content) -> some View {
        content
            .opacity(pulsing ? maxOpacity : minOpacity)
            .animation(.gentlePulse, value: pulsing)
            .onAppear { pulsing = true }
    }
}

extension View {

    /// Applies a gentle looping opacity pulse.
    func gentlePulse(minOpacity: Double = 0.6, maxOpacity: Double = 1.0) -> some View {
        modifier(GentlePulseModifier(minOpacity: minOpacity, maxOpacity: maxOpacity))
    }
}

// MARK: - Typewriter Text Effect

/// A view that reveals its text one character at a time.
struct TypewriterText: View {

    let fullText: String
    let characterDelay: TimeInterval

    @State private var visibleCount: Int = 0

    init(_ text: String, characterDelay: TimeInterval = 0.04) {
        self.fullText = text
        self.characterDelay = characterDelay
    }

    var body: some View {
        Text(String(fullText.prefix(visibleCount)))
            .onAppear {
                visibleCount = 0
                animateNextCharacter()
            }
    }

    private func animateNextCharacter() {
        guard visibleCount < fullText.count else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + characterDelay) {
            visibleCount += 1
            animateNextCharacter()
        }
    }
}
