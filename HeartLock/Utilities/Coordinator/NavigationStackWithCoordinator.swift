// NavigationStackWithCoordinator.swift - HeartLock

import SwiftUI

struct NavigationStackWithCoordinator<Root: View>: View {

    @ObservedObject var coordinator: NavigationFlowCoordinator
    let root: () -> Root

    init(coordinator: NavigationFlowCoordinator, @ViewBuilder root: @escaping () -> Root) {
        self.coordinator = coordinator
        self.root = root
    }

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            root()
                .navigationDestination(for: NavigationItem.self) { item in
                    item.screen.view
                }
        }
        .coordinated(with: coordinator)
    }
}
