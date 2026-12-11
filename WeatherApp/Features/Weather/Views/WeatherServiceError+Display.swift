import SwiftUI

/// The alert text for each failure. This lives with the views so the service layer stays free of UI types.
extension WeatherServiceError {
    var alertTitle: LocalizedStringKey? {
        switch self {
        case .invalidParameter: "Weather for This Area Isn't Available"
        case .cancelled: nil
        case .unknown, .unexpectedCondition, .malformedResponse: "Couldn't Load the Weather"
        }
    }

    var alertMessage: LocalizedStringKey? {
        switch self {
        case .invalidParameter:
            "The weather service doesn't support this area. Close this screen and choose another area."
        case .cancelled:
            nil
        case .unknown, .unexpectedCondition, .malformedResponse:
            "Something went wrong while getting the forecast. Check your connection and try again."
        }
    }
}
