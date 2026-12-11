import Foundation
import YumemiWeather

/// The only type that calls `YumemiWeather`.
nonisolated struct LiveWeatherService: WeatherService {
    @concurrent
    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        let requestBody = try makeRequestBody(WeatherRequestBody(area: area, date: date))
        let responseBody = try await send {
            try await YumemiWeather.asyncFetchWeather(requestBody)
        }
        return try makeWeather(from: decode(WeatherResponseBody.self, from: responseBody))
    }

    @concurrent
    func fetchWeatherList(date: Date) async throws -> [AreaWeather] {
        let requestBody = try makeRequestBody(WeatherListRequestBody(areas: [], date: date))
        let responseBody = try await send {
            try await YumemiWeather.asyncFetchWeatherList(requestBody)
        }
        return try decode([AreaWeatherResponseBody].self, from: responseBody).map { element in
            AreaWeather(area: element.area, weather: try makeWeather(from: element.info))
        }
    }

    private func send(_ call: @escaping @Sendable () async throws -> String) async throws -> String {
        do {
            return try await withCancellation(call)
        } catch is CancellationError {
            throw WeatherServiceError.cancelled
        } catch {
            throw convertToServiceError(error)
        }
    }

    private func makeRequestBody(_ body: some Encodable) throws -> String {
        let encoder: JSONEncoder = .weatherAPI()
        guard let data = try? encoder.encode(body),
              let string = String(data: data, encoding: .utf8) else {
            throw WeatherServiceError.unknown
        }
        return string
    }

    private func decode<T: Decodable>(_ type: T.Type, from responseBody: String) throws -> T {
        let decoder: JSONDecoder = .weatherAPI()
        guard let data = responseBody.data(using: .utf8),
              let decoded = try? decoder.decode(type, from: data) else {
            throw WeatherServiceError.malformedResponse
        }
        return decoded
    }

    private func makeWeather(from response: WeatherResponseBody) throws -> Weather {
        guard let condition = WeatherCondition(rawValue: response.weatherCondition) else {
            throw WeatherServiceError.unexpectedCondition(response.weatherCondition)
        }
        return Weather(
            condition: condition,
            minTemperature: Measurement(value: Double(response.minTemperature), unit: .celsius),
            maxTemperature: Measurement(value: Double(response.maxTemperature), unit: .celsius)
        )
    }

    private func convertToServiceError(_ error: any Error) -> WeatherServiceError {
        guard let error = error as? YumemiWeatherError else { return .unknown }
        switch error {
        case .invalidParameterError: return .invalidParameter
        case .unknownError: return .unknown
        }
    }
}
