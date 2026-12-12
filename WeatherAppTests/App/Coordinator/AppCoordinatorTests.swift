import Testing
@testable import WeatherApp

@MainActor
struct AppCoordinatorTests {
    @Test("Opening a row pushes that area")
    func openDetail() {
        let coordinator = AppCoordinator(service: MockWeatherService())
        coordinator.showWeatherList()

        coordinator.openDetail(AreaWeatherModel(area: "Tokyo", weather: .sample()))

        #expect(coordinator.path == [WeatherDetail(area: "Tokyo")])
        #expect(coordinator.presentedRoute == .weatherList)
    }

    @Test("Popping the detail returns to the list")
    func closeWeather() {
        let coordinator = AppCoordinator(service: MockWeatherService())
        coordinator.showWeatherList()
        coordinator.openDetail(AreaWeatherModel(area: "Tokyo", weather: .sample()))

        coordinator.closeWeather()

        #expect(coordinator.path.isEmpty)
        #expect(coordinator.presentedRoute == .weatherList)
    }

    @Test("Closing the list clears a pushed detail")
    func closeWeatherList() {
        let coordinator = AppCoordinator(service: MockWeatherService())
        coordinator.showWeatherList()
        coordinator.openDetail(AreaWeatherModel(area: "Osaka", weather: .sample()))

        coordinator.closeWeatherList()

        #expect(coordinator.presentedRoute == nil)
        #expect(coordinator.path.isEmpty)
    }
}
