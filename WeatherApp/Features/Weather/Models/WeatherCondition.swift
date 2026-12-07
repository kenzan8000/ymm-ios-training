/// The weather condition the API reports. Raw values match the API strings.
nonisolated enum WeatherCondition: String, Sendable, CaseIterable {
    case sunny
    case cloudy
    case rainy
}
