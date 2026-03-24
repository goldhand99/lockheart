// NavigationItem.swift - HeartLock

import SwiftUI

struct NavigationItem: Identifiable, Hashable {
    let id: UUID
    let screen: NavigationScreen
    weak var coordinator: NavigationFlowCoordinator?

    init(id: UUID = UUID(), screen: NavigationScreen, coordinator: NavigationFlowCoordinator? = nil) {
        self.id = id
        self.screen = screen
        self.coordinator = coordinator
    }

    // MARK: - Hashable

    static func == (lhs: NavigationItem, rhs: NavigationItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
