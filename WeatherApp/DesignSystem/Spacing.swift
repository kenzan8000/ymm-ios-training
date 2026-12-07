import SwiftUI

/// Fixed spacing steps that follow Dynamic Type.
struct Spacing: DynamicProperty {
    @ScaledMetric(relativeTo: .body) var medium: CGFloat = 12
}
