// NavigationFlowCoordinator.swift - HeartLock

import SwiftUI
import Combine

@MainActor
class NavigationFlowCoordinator: ObservableObject {

    // MARK: - Published Properties

    @Published var path: [NavigationItem] = []
    @Published var currentModalItem: NavigationItem?
    @Published var currentFullScreenModalItem: NavigationItem?
    @Published var currentBottomSheetItem: NavigationItem?
    @Published var currentPopupItem: NavigationItem?
    @Published var forceHideTabBar = false

    // MARK: - Coordinator Hierarchy

    var parentCoordinator: NavigationFlowCoordinator?
    var closeSubject: PassthroughSubject<Void, Never>?

    // MARK: - Navigation

    func push(_ item: NavigationItem) {
        path.append(item)
    }

    func push(_ screen: NavigationScreen) {
        let item = NavigationItem(screen: screen, coordinator: self)
        path.append(item)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }

    // MARK: - Modal Presentation

    func presentModal(_ item: NavigationItem) {
        currentModalItem = item
    }

    func presentModal(_ screen: NavigationScreen) {
        let item = NavigationItem(screen: screen, coordinator: self)
        currentModalItem = item
    }

    func presentFullScreenModal(_ item: NavigationItem) {
        currentFullScreenModalItem = item
    }

    func presentFullScreenModal(_ screen: NavigationScreen) {
        let item = NavigationItem(screen: screen, coordinator: self)
        currentFullScreenModalItem = item
    }

    func dismissModal() {
        currentModalItem = nil
        currentFullScreenModalItem = nil
    }

    // MARK: - Bottom Sheet

    func showBottomSheet(_ item: NavigationItem) {
        currentBottomSheetItem = item
    }

    func showBottomSheet(_ screen: NavigationScreen) {
        let item = NavigationItem(screen: screen, coordinator: self)
        currentBottomSheetItem = item
    }

    // MARK: - Popup

    func showPopup(_ item: NavigationItem) {
        currentPopupItem = item
    }

    func showPopup(_ screen: NavigationScreen) {
        let item = NavigationItem(screen: screen, coordinator: self)
        currentPopupItem = item
    }
}
