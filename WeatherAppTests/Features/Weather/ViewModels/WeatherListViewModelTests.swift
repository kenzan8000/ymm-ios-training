import Foundation
import Testing
@testable import WeatherApp

@MainActor
struct WeatherListViewModelTests {
    @Test("A list that has already loaded does not fetch again")
    func loadIfIdleSkipsLoaded() async {
        let gate = FetchGate()
        let viewModel = WeatherListViewModel(service: GatedListService(gate: gate, rows: AreaWeather.samples))

        let first = Task { await viewModel.loadIfIdle() }
        await gate.waitUntilEntered()
        await gate.open()
        await first.value

        await viewModel.loadIfIdle()

        #expect(await gate.callCount == 1)
        #expect(viewModel.phase == .loaded)
    }

    @Test("Load shows the rows the service returns, in order")
    func loadRows() async {
        let rows = AreaWeather.samples
        let viewModel = WeatherListViewModel(service: MockWeatherService(listResult: .success(rows)))

        await viewModel.load()

        #expect(viewModel.rows.map(\.area) == rows.map(\.area))
        #expect(viewModel.rows.map(\.weather) == rows.map(\.weather))
    }

    @Test("A failed load ends loaded")
    func failedLoadEndsLoaded() async {
        let viewModel = WeatherListViewModel(service: MockWeatherService(listResult: .failure(.unknown)))
        #expect(viewModel.phase == .idle)

        await viewModel.load()

        #expect(viewModel.phase == .loaded)
    }

    @Test("A second load updates the same models")
    func loadKeepsModels() async {
        let first = AreaWeather.samples
        let second = [
            AreaWeather(area: "Tokyo", weather: .sample(.rainy)),
            AreaWeather(area: "Osaka", weather: .sample(.sunny)),
            AreaWeather(area: "Sapporo", weather: .sample(.cloudy))
        ]
        let service = SequencedListService(results: ListResults([.success(first), .success(second)]))
        let viewModel = WeatherListViewModel(service: service)
        await viewModel.load()
        let tokyo = viewModel.rows[0]
        #expect(tokyo.weather == first[0].weather)

        await viewModel.load()

        #expect(viewModel.rows[0] === tokyo)
        #expect(tokyo.weather == .sample(.rainy))
        #expect(viewModel.rows.map(\.area) == second.map(\.area))
    }

    @Test(
        "Load shows the error the service throws",
        arguments: [
            WeatherServiceError.invalidParameter,
            .unknown,
            .unexpectedCondition("snowy"),
            .malformedResponse
        ]
    )
    func loadServiceError(_ error: WeatherServiceError) async {
        let viewModel = WeatherListViewModel(service: MockWeatherService(listResult: .failure(error)))

        await viewModel.load()

        #expect(viewModel.alertError == error)
    }

    @Test("Load shows the unknown error when the service throws another error")
    func loadOtherError() async {
        let viewModel = WeatherListViewModel(service: ThrowingListService(error: OtherError()))

        await viewModel.load()

        #expect(viewModel.alertError == .unknown)
    }

    @Test("A failed load keeps the rows already shown")
    func failedLoadKeepsRows() async {
        let service = MockWeatherService(listResult: .failure(.unknown))
        let rows = AreaWeatherModel.samples
        let viewModel = WeatherListViewModel(service: service, rows: rows)

        await viewModel.load()

        #expect(viewModel.rows.map(\.area) == rows.map(\.area))
        #expect(viewModel.rows.map(\.weather) == rows.map(\.weather))
    }

    @Test("A cancelled load shows no error and keeps the rows already shown")
    func cancelledLoadChangesNothing() async {
        let service = MockWeatherService(listResult: .failure(.cancelled))
        let rows = AreaWeatherModel.samples
        let viewModel = WeatherListViewModel(service: service, rows: rows)

        await viewModel.load()

        #expect(viewModel.alertError == nil)
        #expect(viewModel.rows.map(\.weather) == rows.map(\.weather))
        #expect(viewModel.phase == .loaded)
    }

    @Test("A successful load clears the error")
    func loadClearsError() async {
        let viewModel = WeatherListViewModel(service: MockWeatherService(), error: .unknown)
        #expect(viewModel.alertError != nil)

        await viewModel.load()

        #expect(viewModel.alertError == nil)
    }

    @Test("Load is in the loading phase while the service fetches and ends loaded after success")
    func loadingAroundSuccess() async {
        let gate = FetchGate()
        let viewModel = WeatherListViewModel(service: GatedListService(gate: gate, rows: AreaWeather.samples))
        #expect(viewModel.phase == .idle)

        let load = Task { await viewModel.load() }
        await gate.waitUntilEntered()
        #expect(viewModel.phase == .loading)

        await gate.open()
        await load.value
        #expect(viewModel.phase == .loaded)
        #expect(viewModel.rows.map(\.area) == AreaWeather.samples.map(\.area))
        #expect(viewModel.rows.map(\.weather) == AreaWeather.samples.map(\.weather))
    }

    @Test("Load does not call the service again while one is in flight")
    func loadWhileLoading() async {
        let gate = FetchGate()
        let viewModel = WeatherListViewModel(service: GatedListService(gate: gate, rows: AreaWeather.samples))

        let first = Task { await viewModel.load() }
        await gate.waitUntilEntered()
        let second = Task { await viewModel.load() }
        await second.value

        await gate.open()
        await first.value
        #expect(await gate.callCount == 1)
    }

    @Test("The view model is released after its in-flight load is cancelled")
    func releasedAfterCancel() async {
        weak var weakViewModel: WeatherListViewModel?
        do {
            let viewModel = WeatherListViewModel(service: WaitingListService())
            weakViewModel = viewModel
            let load = Task { await viewModel.load() }
            while viewModel.phase != .loading { await Task.yield() }

            load.cancel()
            await load.value
        }

        #expect(weakViewModel == nil)
    }

    @Test("Dismissing the error clears it")
    func dismissError() {
        let viewModel = WeatherListViewModel(service: MockWeatherService(), error: .unknown)
        #expect(viewModel.alertError != nil)

        viewModel.dismissError()

        #expect(viewModel.alertError == nil)
    }
}

private struct SequencedListService: WeatherService {
    let results: ListResults

    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        .sample()
    }

    func fetchWeatherList(date: Date) async throws -> [AreaWeather] {
        try await results.next()
    }
}

private actor ListResults {
    private var results: [Result<[AreaWeather], WeatherServiceError>]

    init(_ results: [Result<[AreaWeather], WeatherServiceError>]) {
        self.results = results
    }

    func next() throws -> [AreaWeather] {
        try results.removeFirst().get()
    }
}

private struct GatedListService: WeatherService {
    let gate: FetchGate
    let rows: [AreaWeather]

    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        .sample()
    }

    func fetchWeatherList(date: Date) async throws -> [AreaWeather] {
        await gate.enter()
        return rows
    }
}

/// Waits until its task is cancelled, then throws `.cancelled` like `LiveWeatherService`.
private struct WaitingListService: WeatherService {
    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        .sample()
    }

    func fetchWeatherList(date: Date) async throws -> [AreaWeather] {
        do {
            try await Task.sleep(for: .seconds(60))
        } catch {
            throw WeatherServiceError.cancelled
        }
        return AreaWeather.samples
    }
}

private struct ThrowingListService: WeatherService {
    let error: any Error

    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        throw error
    }

    func fetchWeatherList(date: Date) async throws -> [AreaWeather] {
        throw error
    }
}
