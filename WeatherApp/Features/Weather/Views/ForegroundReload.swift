import SwiftUI

/// Calls a reload action when the app becomes active after it was in the background.
struct ForegroundReload {
    private var wasInBackground = false

    mutating func handle(_ phase: ScenePhase, reload: () -> Void) {
        switch phase {
        case .background:
            wasInBackground = true
        case .active where wasInBackground:
            wasInBackground = false
            reload()
        case .active, .inactive:
            break
        @unknown default:
            break
        }
    }
}
