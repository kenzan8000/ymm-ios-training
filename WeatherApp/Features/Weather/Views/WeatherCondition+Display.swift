import SwiftUI

/// How each condition looks. This lives with the views so the model stays free of UI types.
extension WeatherCondition {
    var image: ImageResource {
        switch self {
        case .sunny: .weatherSunny
        case .cloudy: .weatherCloudy
        case .rainy: .weatherRainy
        }
    }

    var tint: Color {
        switch self {
        case .sunny: .orange
        case .cloudy: .gray
        case .rainy: .blue
        }
    }
}
