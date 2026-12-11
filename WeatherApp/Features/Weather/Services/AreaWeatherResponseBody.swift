/// One element of the response body `YumemiWeather` returns for the weather list.
nonisolated struct AreaWeatherResponseBody: Decodable, Sendable {
    let area: String
    let info: WeatherResponseBody
}
