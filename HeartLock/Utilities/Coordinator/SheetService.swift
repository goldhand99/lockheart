// SheetService.swift - HeartLock

import SwiftUI
import Combine

@MainActor
class SheetService: ObservableObject {

    static let shared = SheetService()

    @Published var isPresenting = false
    @Published var activeSheetId: UUID?

    private init() {}

    func beginPresentation(id: UUID) {
        activeSheetId = id
        isPresenting = true
    }

    func endPresentation() {
        activeSheetId = nil
        isPresenting = false
    }

    func isActive(id: UUID) -> Bool {
        activeSheetId == id
    }
}
