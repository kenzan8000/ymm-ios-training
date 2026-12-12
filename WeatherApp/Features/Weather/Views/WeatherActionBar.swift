import SwiftUI

struct WeatherActionBar: View {
    var onReload: () -> Void = {}
    var isReloadDisabled = false

    private let stepSpacing = StepSpacing()

    var body: some View {
        Button("Reload", action: onReload)
            .disabled(isReloadDisabled)
            .fixedSize()
            .padding(.horizontal, stepSpacing.medium)
            .frame(maxWidth: .infinity)
            .font(.body)
    }
}

#Preview {
    WeatherActionBar()
        .frame(width: 195)
}
