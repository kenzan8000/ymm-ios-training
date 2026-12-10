import Foundation
import Testing
@testable import WeatherApp

@MainActor
struct WeatherViewModelTests {
    @Test("Reload shows the condition the service returns", arguments: WeatherCondition.allCases)
    func reloadCondition(_ condition: WeatherCondition) async {
        let service = MockWeatherService(result: .success(.sample(condition)))
        let viewModel = WeatherViewModel(service: service)

        await viewModel.reload()

        #expect(viewModel.weather?.condition == condition)
    }

    @Test("Reload applies the minimum and maximum temperatures")
    func reloadTemperatures() async {
        let weather = Weather(
            condition: .cloudy,
            minTemperature: Measurement(value: 3, unit: .celsius),
            maxTemperature: Measurement(value: 18, unit: .celsius)
        )
        let viewModel = WeatherViewModel(service: MockWeatherService(result: .success(weather)))

        await viewModel.reload()

        #expect(viewModel.weather?.minTemperature == Measurement(value: 3, unit: .celsius))
        #expect(viewModel.weather?.maxTemperature == Measurement(value: 18, unit: .celsius))
    }

    @Test(
        "Reload shows the error the service throws",
        arguments: [
            WeatherServiceError.invalidParameter,
            .unknown,
            .unexpectedCondition("snowy"),
            .malformedResponse
        ]
    )
    func reloadServiceError(_ error: WeatherServiceError) async {
        let viewModel = WeatherViewModel(service: MockWeatherService(result: .failure(error)))

        await viewModel.reload()

        #expect(viewModel.error == error)
    }

    @Test("Reload shows the unknown error when the service throws another error")
    func reloadOtherError() async {
        let viewModel = WeatherViewModel(service: ThrowingWeatherService(error: CancellationError()))

        await viewModel.reload()

        #expect(viewModel.error == .unknown)
    }

    @Test("A failed reload keeps the weather already shown")
    func failedReloadKeepsWeather() async {
        let weather = Weather.sample(.rainy)
        let service = MockWeatherService(result: .failure(.unknown))
        let viewModel = WeatherViewModel(service: service, weather: weather)
        #expect(viewModel.weather == weather)

        await viewModel.reload()

        #expect(viewModel.weather == weather)
    }

    @Test("A successful reload clears the error")
    func reloadClearsError() async {
        let viewModel = WeatherViewModel(service: MockWeatherService(), error: .unknown)
        #expect(viewModel.error != nil)

        await viewModel.reload()

        #expect(viewModel.error == nil)
    }

    @Test("Dismissing the error clears it")
    func dismissError() {
        let viewModel = WeatherViewModel(service: MockWeatherService(), error: .unknown)
        #expect(viewModel.error != nil)

        viewModel.dismissError()

        #expect(viewModel.error == nil)
    }
}

private struct ThrowingWeatherService: WeatherService {
    let error: any Error

    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        throw error
    }
}
