import SwiftUI

/// Fixed spacing steps that follow Dynamic Type.
struct StepSpacing: DynamicProperty {
    @ScaledMetric(relativeTo: .body) var medium: CGFloat = 12
    @ScaledMetric(relativeTo: .body) var large: CGFloat = 80
}
