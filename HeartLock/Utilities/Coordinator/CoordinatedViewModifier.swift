// CoordinatedViewModifier.swift - HeartLock

import SwiftUI

struct CoordinatedViewModifier: ViewModifier {

    @ObservedObject var coordinator: NavigationFlowCoordinator

    func body(content: Content) -> some View {
        content
            .sheet(item: $coordinator.currentModalItem) { item in
                item.screen.view
            }
            .fullScreenCover(item: $coordinator.currentFullScreenModalItem) { item in
                item.screen.view
            }
            .sheet(item: $coordinator.currentBottomSheetItem) { item in
                item.screen.view
                    .presentationDetents([.medium, .large])
            }
            .overlay {
                if let popupItem = coordinator.currentPopupItem {
                    popupItem.screen.view
                        .transition(.opacity)
                        .onTapGesture {
                            coordinator.currentPopupItem = nil
                        }
                }
            }
            .animation(.easeInOut, value: coordinator.currentPopupItem)
    }
}
