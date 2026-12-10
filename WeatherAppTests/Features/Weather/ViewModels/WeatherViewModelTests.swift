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
}
