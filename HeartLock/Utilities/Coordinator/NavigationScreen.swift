// NavigationScreen.swift - HeartLock

import SwiftUI

enum NavigationScreen {
    case generic(AnyView)

    @ViewBuilder
    var view: some View {
        switch self {
        case .generic(let anyView):
            anyView
        }
    }
}
