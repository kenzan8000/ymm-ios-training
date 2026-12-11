import SwiftUI

@MainActor
protocol ForegroundReload {
    mutating func handle(_ phase: ScenePhase, reload: () -> Void)
}

/// Calls a reload action when the app becomes active after it was in the background.
@MainActor
struct AppForegroundReload: ForegroundReload {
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

@MainActor
struct ListForegroundReload: ForegroundReload {
    private var foregroundReload = AppForegroundReload()
    private let isWeatherScreenOpen: @MainActor () -> Bool

    init(isWeatherScreenOpen: @escaping @MainActor () -> Bool) {
        self.isWeatherScreenOpen = isWeatherScreenOpen
    }

    mutating func handle(_ phase: ScenePhase, reload: () -> Void) {
        foregroundReload.handle(phase) {
            guard !isWeatherScreenOpen() else { return }
            reload()
        }
    }
}
