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

    // TODO: Replace with an Encodable request DTO (session 5).
    private func makeRequestBody(area: String, date: Date) throws -> String {
        let object = ["area": area, "date": date.formatted(.iso8601)]
        guard let data = try? JSONSerialization.data(withJSONObject: object),
              let body = String(data: data, encoding: .utf8) else {
            throw WeatherServiceError.unknown
        }
        return body
    }

    // TODO: Replace with a Decodable response DTO (session 5).
    private func makeWeather(from responseBody: String) throws -> Weather {
        guard let data = responseBody.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let value = object["weather_condition"] as? String,
              let minimum = object["min_temperature"] as? Int,
              let maximum = object["max_temperature"] as? Int else {
            throw WeatherServiceError.malformedResponse
        }
        guard let condition = WeatherCondition(rawValue: value) else {
            throw WeatherServiceError.unexpectedCondition(value)
        }
        return Weather(
            condition: condition,
            minTemperature: Measurement(value: Double(minimum), unit: .celsius),
            maxTemperature: Measurement(value: Double(maximum), unit: .celsius)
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
