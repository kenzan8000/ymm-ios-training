import Foundation

/// The temperatures as text in the user's region. This lives with the views so the model stays free of display code.
extension Weather {
    var minTemperatureText: String {
        minTemperature.formatted(.measurement(width: .narrow, usage: .weather))
    }

    var maxTemperatureText: String {
        maxTemperature.formatted(.measurement(width: .narrow, usage: .weather))
    }
}
