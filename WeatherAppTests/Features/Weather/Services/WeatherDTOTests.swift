import Foundation
import Testing
@testable import WeatherApp

struct WeatherDTOTests {
    @Test("The request body has the keys area and date, with the date in the API format")
    func requestBody() throws {
        let requestBody = WeatherRequestBody(area: "Tokyo", date: Date(timeIntervalSince1970: 1_700_000_000))

        let encoder: JSONEncoder = .weatherAPI()

        let data = try encoder.encode(requestBody)
        let body = try #require(try JSONSerialization.jsonObject(with: data) as? [String: String])

        #expect(Set(body.keys) == ["area", "date"])
        #expect(body["area"] == "Tokyo")
        let date = try #require(body["date"])
        #expect(date.wholeMatch(of: /\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(Z|[+-]\d{2}:\d{2})/) != nil)
    }

    @Test("The response body maps its snake_case keys to the response fields")
    func responseBody() throws {
        let json = #"{"weather_condition": "rainy", "min_temperature": 4, "max_temperature": 12}"#
        let decoder: JSONDecoder = .weatherAPI()

        let responseBody = try decoder.decode(WeatherResponseBody.self, from: Data(json.utf8))

        #expect(responseBody.weatherCondition == "rainy")
        #expect(responseBody.minTemperature == 4)
        #expect(responseBody.maxTemperature == 12)
    }

    @Test("A response body with an extra field still decodes")
    func responseBodyExtraField() throws {
        let json = #"{"weather_condition": "rainy", "min_temperature": 4, "max_temperature": 12, "humidity": 80}"#
        let decoder: JSONDecoder = .weatherAPI()

        let responseBody = try decoder.decode(WeatherResponseBody.self, from: Data(json.utf8))

        #expect(responseBody.weatherCondition == "rainy")
        #expect(responseBody.minTemperature == 4)
        #expect(responseBody.maxTemperature == 12)
    }

    @Test("A response body with a missing field fails to decode")
    func responseBodyMissingField() {
        let json = #"{"weather_condition": "rainy", "min_temperature": 4}"#
        let decoder: JSONDecoder = .weatherAPI()

        #expect(throws: DecodingError.self) {
            try decoder.decode(WeatherResponseBody.self, from: Data(json.utf8))
        }
    }
}
