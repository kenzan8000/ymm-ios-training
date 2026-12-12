nonisolated enum Route: Hashable, Identifiable {
    case weatherList

    var id: Self { self }
}

/// The pushed weather screen, identified by its area name.
nonisolated struct WeatherDetail: Hashable, Sendable {
    let area: String
}
