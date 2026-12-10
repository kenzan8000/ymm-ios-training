import SwiftUI

/// The Close and Reload buttons.
struct WeatherActionBar: View {
    var onClose: () -> Void = {}
    var onReload: () -> Void = {}
    var isReloadDisabled = false

    private let stepSpacing = StepSpacing()

    var body: some View {
        HStack(spacing: 0) {
            Button("Close", action: onClose)
                .fixedSize()
                .padding(.horizontal, stepSpacing.medium)
                .frame(maxWidth: .infinity)
            Button("Reload", action: onReload)
                .disabled(isReloadDisabled)
                .fixedSize()
                .padding(.horizontal, stepSpacing.medium)
                .frame(maxWidth: .infinity)
        }
        .font(.body)
    }
}

#Preview {
    WeatherActionBar()
        .frame(width: 195)
}
