import SwiftUI

/// The weather screen: the weather image with its temperature labels, and the Close and Reload buttons.
struct WeatherView: View {
    private let viewModel: WeatherViewModel
    private let onClose: () -> Void
    private let onReload: () -> Void
    private let stepSpacing = StepSpacing()
    private let cornerRadius = CornerRadius()

    init(
        viewModel: WeatherViewModel,
        onClose: @escaping () -> Void = {},
        onReload: @escaping () -> Void = {}
    ) {
        self.viewModel = viewModel
        self.onClose = onClose
        self.onReload = onReload
    }

    var body: some View {
        VStack(spacing: stepSpacing.large) {
            // Invisible copy of the bar below. It balances the space so the summary stays centered.
            WeatherActionBar().hidden()
            WeatherSummaryView(weather: viewModel.weather)
                .overlay {
                    if viewModel.isLoading {
                        ProgressView()
                            .controlSize(.large)
                            .padding(stepSpacing.medium)
                            .background(.regularMaterial, in: .rect(cornerRadius: cornerRadius.medium))
                    }
                }
            WeatherActionBar(onClose: onClose, onReload: onReload, isReloadDisabled: viewModel.isLoading)
        }
        .containerRelativeFrame(.horizontal) { width, _ in width / 2 }
        .alert(
            alertTitle,
            isPresented: isShowingError,
            presenting: viewModel.alertError
        ) { _ in
            Button("Dismiss", role: .cancel) {}
        } message: { error in
            if let message = error.alertMessage {
                Text(message)
            }
        }
    }

    private var alertTitle: Text {
        guard let title = viewModel.alertError?.alertTitle else { return Text(verbatim: "") }
        return Text(title)
    }

    private var isShowingError: Binding<Bool> {
        Binding(
            get: { viewModel.alertError != nil },
            set: { isShowing in
                if !isShowing { viewModel.dismissError() }
            }
        )
    }
}

#Preview("Default") {
    WeatherView(viewModel: WeatherViewModel(area: "Tokyo", service: MockWeatherService()))
}

#Preview("Cloudy") {
    WeatherView(viewModel: WeatherViewModel(area: "Tokyo", service: MockWeatherService(), weather: .sample(.cloudy)))
}

#Preview("Rainy") {
    WeatherView(viewModel: WeatherViewModel(area: "Tokyo", service: MockWeatherService(), weather: .sample(.rainy)))
}

#Preview("Loading") {
    WeatherView(viewModel: WeatherViewModel(
        area: "Tokyo",
        service: MockWeatherService(),
        weather: .sample(),
        isLoading: true
    ))
}

#Preview("Unknown error") {
    WeatherView(viewModel: WeatherViewModel(
        area: "Tokyo",
        service: MockWeatherService(),
        weather: .sample(),
        error: .unknown
    ))
}

#Preview("Invalid parameter") {
    WeatherView(viewModel: WeatherViewModel(
        area: "Tokyo",
        service: MockWeatherService(),
        weather: .sample(),
        error: .invalidParameter
    ))
}

#Preview("Large text") {
    WeatherView(viewModel: WeatherViewModel(area: "Tokyo", service: MockWeatherService(), weather: .sample()))
        .dynamicTypeSize(.accessibility3)
}

#Preview("Landscape", traits: .landscapeLeft) {
    WeatherView(viewModel: WeatherViewModel(area: "Tokyo", service: MockWeatherService(), weather: .sample()))
}
