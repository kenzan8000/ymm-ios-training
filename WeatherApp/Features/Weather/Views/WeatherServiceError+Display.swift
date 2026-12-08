import SwiftUI

/// The alert text for each failure. This lives with the views so the service layer stays free of UI types.
extension WeatherServiceError {
    var alertTitle: LocalizedStringKey {
        switch self {
        case .invalidParameter: "Weather for This Area Isn't Available"
        case .unknown, .unexpectedCondition: "Couldn't Load the Weather"
        }
    }

    var alertMessage: LocalizedStringKey {
        switch self {
        case .invalidParameter:
            "The app asked for an area the weather service doesn't recognize. Please try again later."
        case .unknown, .unexpectedCondition:
            "Something went wrong while getting the forecast. Check your connection and try again."
        }
    }

    /// Trying the same request again can only help when the failure was temporary.
    var canRetry: Bool {
        switch self {
        case .invalidParameter: false
        case .unknown, .unexpectedCondition: true
        }
    }
}
