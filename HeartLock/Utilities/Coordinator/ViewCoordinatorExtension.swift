// ViewCoordinatorExtension.swift - HeartLock

import SwiftUI

extension View {
    func coordinated(with coordinator: NavigationFlowCoordinator) -> some View {
        modifier(CoordinatedViewModifier(coordinator: coordinator))
    }
}
