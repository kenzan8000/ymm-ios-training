import SwiftUI

@main struct WeatherApp: App {
    @State private var viewModel = WeatherViewModel(service: LiveWeatherService())

    var body: some Scene {
        WindowGroup {
            WeatherView(viewModel: viewModel)
        }
    }
}
