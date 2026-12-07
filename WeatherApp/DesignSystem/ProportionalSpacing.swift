import SwiftUI

/// Spacing that is proportional to a base length and also follows Dynamic Type.
///
/// The proportional part adapts to the screen size, because the caller passes a base
/// derived from the available space. The text scale adapts to the user's text size.
struct ProportionalSpacing: DynamicProperty {
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1

    /// Returns `base * ratio`, multiplied by the current Dynamic Type scale.
    func value(ratio: CGFloat, of base: CGFloat) -> CGFloat {
        base * ratio * textScale
    }
}
