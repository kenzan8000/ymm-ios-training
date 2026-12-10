import SwiftUI

struct WeatherScreen: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var viewModel: WeatherViewModel
    @State private var foregroundReload = ForegroundReload()
    private let onClose: () -> Void

    init(viewModel: WeatherViewModel, onClose: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onClose = onClose
    }

    var body: some View {
        WeatherView(viewModel: viewModel, onClose: onClose)
            .onChange(of: scenePhase) { _, phase in
                foregroundReload.handle(phase) {
                    Task { await viewModel.reload() }
                }
            }
    }
}

#Preview {
    WeatherScreen(viewModel: WeatherViewModel(service: MockWeatherService()), onClose: {})
}
