import SwiftUI

@main struct WeatherApp: App {
    @State private var coordinator = AppCoordinator(service: LiveWeatherService())

    var body: some Scene {
        WindowGroup {
            RootView(coordinator: coordinator)
        }
    }
}
