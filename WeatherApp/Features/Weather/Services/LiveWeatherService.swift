import Foundation
import YumemiWeather

/// The only type that calls `YumemiWeather`.
nonisolated struct LiveWeatherService: WeatherService {
    @concurrent
    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        let requestBody = try makeRequestBody(area: area, date: date)
        let responseBody: String
        do {
            responseBody = try await withCancellation {
                try await YumemiWeather.asyncFetchWeather(requestBody)
            }
        } catch is CancellationError {
            throw WeatherServiceError.cancelled
        } catch {
            throw convertToServiceError(error)
        }
        return try makeWeather(from: responseBody)
    }

    private func makeRequestBody(area: String, date: Date) throws -> String {
        let encoder: JSONEncoder = .weatherAPI()
        guard let data = try? encoder.encode(WeatherRequestBody(area: area, date: date)),
              let body = String(data: data, encoding: .utf8) else {
            throw WeatherServiceError.unknown
        }
        return body
    }

    private func makeWeather(from responseBody: String) throws -> Weather {
        let decoder: JSONDecoder = .weatherAPI()
        guard let data = responseBody.data(using: .utf8),
              let response = try? decoder.decode(WeatherResponseBody.self, from: data) else {
            throw WeatherServiceError.malformedResponse
        }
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
