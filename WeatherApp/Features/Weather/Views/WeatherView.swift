import SwiftUI

/// The weather screen: the weather image with its temperature labels, and the Close and Reload buttons.
struct WeatherView: View {
    private static let gapRatio: CGFloat = 0.4

    private let viewModel: WeatherViewModel
    private let proportionalSpacing = ProportionalSpacing()
    // Rough text heights, only used to work out how much the image has to shrink.
    @ScaledMetric(relativeTo: .title3) private var labelHeight: CGFloat = 28
    @ScaledMetric(relativeTo: .body) private var buttonHeight: CGFloat = 44

    init(viewModel: WeatherViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        GeometryReader { proxy in
            let side = imageSide(in: proxy.size)
            let gap = proportionalSpacing.value(ratio: Self.gapRatio, of: side)
            WeatherSummaryView(condition: viewModel.weather?.condition, side: side)
                .overlay(alignment: .bottom) {
                    WeatherActionBar(width: side) {
                    } onReload: {
                        Task { await viewModel.reload() }
                    }
                    .alignmentGuide(.bottom) { $0[.top] - gap }
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .alert(
            alertTitle,
            isPresented: isShowingError,
            presenting: viewModel.error
        ) { error in
            if error.canRetry {
                Button("Try Again") {
                    Task { await viewModel.reload() }
                }
                .keyboardShortcut(.defaultAction)
                Button("Cancel", role: .cancel) {}
            } else {
                Button("Dismiss", role: .cancel) {}
            }
        } message: { error in
            Text(error.alertMessage)
        }
    }

    private var alertTitle: Text {
        guard let error = viewModel.error else { return Text(verbatim: "") }
        return Text(error.alertTitle)
    }

    private var isShowingError: Binding<Bool> {
        Binding(
            get: { viewModel.error != nil },
            set: { isShowing in
                if !isShowing { viewModel.dismissError() }
            }
        )
    }

    // Largest side with: side + labelHeight + 2 * (gapPerSide * side + buttonHeight) <= height
    // (the summary is centered, so the space below it is mirrored above it).
    private func imageSide(in size: CGSize) -> CGFloat {
        let gapPerSide = proportionalSpacing.value(ratio: Self.gapRatio, of: 1)
        let fixedHeight = labelHeight + 2 * buttonHeight
        let sideFittingHeight = (size.height - fixedHeight) / (1 + 2 * gapPerSide)
        return max(0, min(size.width / 2, sideFittingHeight))
    }
}

#Preview("Default") {
    WeatherView(viewModel: WeatherViewModel(service: MockWeatherService()))
}

#Preview("Cloudy") {
    WeatherView(viewModel: WeatherViewModel(service: MockWeatherService(), weather: .sample(.cloudy)))
}

#Preview("Rainy") {
    WeatherView(viewModel: WeatherViewModel(service: MockWeatherService(), weather: .sample(.rainy)))
}

#Preview("Unknown error") {
    WeatherView(viewModel: WeatherViewModel(service: MockWeatherService(), weather: .sample(), error: .unknown))
}

#Preview("Invalid parameter") {
    WeatherView(viewModel: WeatherViewModel(
        service: MockWeatherService(),
        weather: .sample(),
        error: .invalidParameter
    ))
}

#Preview("Large text") {
    WeatherView(viewModel: WeatherViewModel(service: MockWeatherService(), weather: .sample()))
        .dynamicTypeSize(.accessibility3)
}

#Preview("Landscape", traits: .landscapeLeft) {
    WeatherView(viewModel: WeatherViewModel(service: MockWeatherService(), weather: .sample()))
}
