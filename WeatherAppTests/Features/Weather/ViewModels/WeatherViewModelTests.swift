import Foundation
import Testing
@testable import WeatherApp

@MainActor
struct WeatherViewModelTests {
    @Test("Reload shows the condition the service returns", arguments: WeatherCondition.allCases)
    func reloadCondition(_ condition: WeatherCondition) async {
        let service = MockWeatherService(result: .success(.sample(condition)))
        let viewModel = WeatherViewModel(area: "Tokyo", service: service)

        await viewModel.reload()

        #expect(viewModel.weather?.condition == condition)
    }

    @Test("Reload fetches the area the view model was created with")
    func reloadArea() async {
        let areas = RequestedAreas()
        let viewModel = WeatherViewModel(area: "Osaka", service: RecordingWeatherService(areas: areas))

        await viewModel.reload()

        #expect(await areas.values == ["Osaka"])
    }

    @Test("Reload if empty fetches when there is no weather")
    func reloadIfEmptyWithoutWeather() async {
        let areas = RequestedAreas()
        let viewModel = WeatherViewModel(area: "Osaka", service: RecordingWeatherService(areas: areas))

        await viewModel.reloadIfEmpty()

        #expect(await areas.values == ["Osaka"])
        #expect(viewModel.weather == .sample())
    }

    @Test("Reload if empty does not fetch when the weather is already shown")
    func reloadIfEmptyWithWeather() async {
        let areas = RequestedAreas()
        let weather = Weather.sample(.rainy)
        let viewModel = WeatherViewModel(
            area: "Osaka",
            service: RecordingWeatherService(areas: areas),
            weather: weather
        )

        await viewModel.reloadIfEmpty()

        #expect(await areas.values.isEmpty)
        #expect(viewModel.weather == weather)
    }

    @Test("Reload applies the minimum and maximum temperatures")
    func reloadTemperatures() async {
        let weather = Weather(
            condition: .cloudy,
            minTemperature: Measurement(value: 3, unit: .celsius),
            maxTemperature: Measurement(value: 18, unit: .celsius)
        )
        let viewModel = WeatherViewModel(area: "Tokyo", service: MockWeatherService(result: .success(weather)))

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
        let viewModel = WeatherViewModel(area: "Tokyo", service: MockWeatherService(result: .failure(error)))

        await viewModel.reload()

        #expect(viewModel.alertError == error)
    }

    @Test("Reload shows the unknown error when the service throws another error")
    func reloadOtherError() async {
        let viewModel = WeatherViewModel(area: "Tokyo", service: ThrowingWeatherService(error: OtherError()))

        await viewModel.reload()

        #expect(viewModel.alertError == .unknown)
    }

    @Test("A cancelled reload shows no error and keeps the weather already shown")
    func cancelledReloadChangesNothing() async {
        let weather = Weather.sample(.rainy)
        let viewModel = WeatherViewModel(
            area: "Tokyo",
            service: MockWeatherService(result: .failure(.cancelled)),
            weather: weather
        )

        await viewModel.reload()

        #expect(viewModel.alertError == nil)
        #expect(viewModel.weather == weather)
    }

    @Test("A cancelled reload stops loading")
    func cancelledReloadStopsLoading() async {
        let viewModel = WeatherViewModel(area: "Tokyo", service: MockWeatherService(result: .failure(.cancelled)))

        await viewModel.reload()

        #expect(!viewModel.isLoading)
    }

    @Test("A failed reload keeps the weather already shown")
    func failedReloadKeepsWeather() async {
        let weather = Weather.sample(.rainy)
        let service = MockWeatherService(result: .failure(.unknown))
        let viewModel = WeatherViewModel(area: "Tokyo", service: service, weather: weather)
        #expect(viewModel.weather == weather)

        await viewModel.reload()

        #expect(viewModel.weather == weather)
    }

    @Test("A successful reload clears the error")
    func reloadClearsError() async {
        let viewModel = WeatherViewModel(area: "Tokyo", service: MockWeatherService(), error: .unknown)
        #expect(viewModel.alertError != nil)

        await viewModel.reload()

        #expect(viewModel.alertError == nil)
    }

    @Test("Reload is loading while the service fetches and stops after success")
    func loadingAroundSuccess() async {
        let gate = FetchGate()
        let service = GatedWeatherService(gate: gate, result: .success(.sample()))
        let viewModel = WeatherViewModel(area: "Tokyo", service: service)
        #expect(!viewModel.isLoading)

        let reload = Task { await viewModel.reload() }
        await gate.waitUntilEntered()
        #expect(viewModel.isLoading)

        await gate.open()
        await reload.value
        #expect(!viewModel.isLoading)
        #expect(viewModel.weather == .sample())
    }

    @Test("Reload stops loading after a failure")
    func loadingAroundFailure() async {
        let gate = FetchGate()
        let service = GatedWeatherService(gate: gate, result: .failure(.unknown))
        let viewModel = WeatherViewModel(area: "Tokyo", service: service)

        let reload = Task { await viewModel.reload() }
        await gate.waitUntilEntered()
        #expect(viewModel.isLoading)

        await gate.open()
        await reload.value
        #expect(!viewModel.isLoading)
        #expect(viewModel.alertError == .unknown)
    }

    @Test("Reload does not call the service again while one is in flight")
    func reloadWhileLoading() async {
        let gate = FetchGate()
        let service = GatedWeatherService(gate: gate, result: .success(.sample()))
        let viewModel = WeatherViewModel(area: "Tokyo", service: service)

        let first = Task { await viewModel.reload() }
        await gate.waitUntilEntered()
        let second = Task { await viewModel.reload() }
        await second.value

        await gate.open()
        await first.value
        #expect(await gate.callCount == 1)
    }

    @Test("The view model is released after its in-flight reload is cancelled")
    func releasedAfterCancel() async {
        weak var weakViewModel: WeatherViewModel?
        do {
            let viewModel = WeatherViewModel(area: "Tokyo", service: WaitingWeatherService())
            weakViewModel = viewModel
            let reload = Task { await viewModel.reload() }
            while !viewModel.isLoading { await Task.yield() }

            reload.cancel()
            await reload.value
        }

        #expect(weakViewModel == nil)
    }

    @Test("Dismissing the error clears it")
    func dismissError() {
        let viewModel = WeatherViewModel(area: "Tokyo", service: MockWeatherService(), error: .unknown)
        #expect(viewModel.alertError != nil)

        viewModel.dismissError()

        #expect(viewModel.alertError == nil)
    }
}

private actor RequestedAreas {
    private(set) var values: [String] = []

    func record(_ area: String) {
        values.append(area)
    }
}

private struct RecordingWeatherService: WeatherService {
    let areas: RequestedAreas

    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        await areas.record(area)
        return .sample()
    }

    func fetchWeatherList(date: Date) async throws -> [AreaWeather] {
        []
    }
}

private struct GatedWeatherService: WeatherService {
    let gate: FetchGate
    let result: Result<Weather, WeatherServiceError>

    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        await gate.enter()
        return try result.get()
    }

    func fetchWeatherList(date: Date) async throws -> [AreaWeather] {
        []
    }
}

/// Waits until its task is cancelled, then throws `.cancelled` like `LiveWeatherService`.
private struct WaitingWeatherService: WeatherService {
    private let seconds: Int

    init(seconds: Int = 60) {
        self.seconds = seconds
    }

    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        do {
            try await Task.sleep(for: .seconds(seconds))
        } catch {
            throw WeatherServiceError.cancelled
        }
        return .sample()
    }

    func fetchWeatherList(date: Date) async throws -> [AreaWeather] {
        []
    }
}

private struct ThrowingWeatherService: WeatherService {
    let error: any Error

    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        throw error
    }

    func fetchWeatherList(date: Date) async throws -> [AreaWeather] {
        throw error
    }
}
