import Foundation
import YumemiWeather

/// The only type that calls `YumemiWeather`.
nonisolated struct LiveWeatherService: WeatherService {
    @concurrent
    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        let requestBody = try makeRequestBody(area: area, date: date)
        let responseBody: String
        do {
            responseBody = try YumemiWeather.fetchWeather(requestBody)
        } catch {
            throw convertToServiceError(error)
        }
        return try makeWeather(from: responseBody)
    }

    private func makeRequestBody(area: String, date: Date) throws -> String {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .formatted(makeDateFormatter())
        guard let data = try? encoder.encode(WeatherRequest(area: area, date: date)),
              let body = String(data: data, encoding: .utf8) else {
            throw WeatherServiceError.unknown
        }
        return body
    }

    private func makeWeather(from responseBody: String) throws -> Weather {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        guard let data = responseBody.data(using: .utf8),
              let response = try? decoder.decode(WeatherResponse.self, from: data) else {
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

    private func makeDateFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZZZZZ"
        return formatter
    }

    private func convertToServiceError(_ error: any Error) -> WeatherServiceError {
        guard let error = error as? YumemiWeatherError else { return .unknown }
        switch error {
        case .invalidParameterError: return .invalidParameter
        case .unknownError: return .unknown
        }
    }
}
