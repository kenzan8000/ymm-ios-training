import SwiftUI

/// The alert text for each failure. This lives with the views so the service layer stays free of UI types.
extension WeatherServiceError {
    var alertTitle: LocalizedStringKey {
        switch self {
        case .invalidParameter: "Weather for This Area Isn't Available"
        case .unknown, .unexpectedCondition, .malformedResponse: "Couldn't Load the Weather"
        }
    }

    var alertMessage: LocalizedStringKey {
        switch self {
        case .invalidParameter:
            // TODO: Suggest choosing another area once the list screen exists (session 13).
            "The weather service doesn't support this area."
        case .unknown, .unexpectedCondition, .malformedResponse:
            "Something went wrong while getting the forecast. Check your connection and try again."
        }
    }

    /// Trying the same request again can only help when the failure was temporary.
    var canRetry: Bool {
        switch self {
        case .invalidParameter: false
        case .unknown, .unexpectedCondition, .malformedResponse: true
        }
    }
}
