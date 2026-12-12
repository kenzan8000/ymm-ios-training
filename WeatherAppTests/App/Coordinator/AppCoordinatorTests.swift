import Testing
@testable import WeatherApp

@MainActor
struct AppCoordinatorTests {
    @Test("Opening a row pushes that area")
    func openDetail() {
        let coordinator = AppCoordinator(service: MockWeatherService())

        coordinator.openDetail(AreaWeatherModel(area: "Tokyo", weather: .sample()))

        #expect(coordinator.path == [WeatherDetail(area: "Tokyo")])
    }

    @Test("Popping the detail clears the path")
    func closeWeather() {
        let coordinator = AppCoordinator(service: MockWeatherService())
        coordinator.openDetail(AreaWeatherModel(area: "Tokyo", weather: .sample()))

        coordinator.closeWeather()

        #expect(coordinator.path.isEmpty)
    }
}
