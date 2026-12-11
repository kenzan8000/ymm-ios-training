import SwiftUI

struct WeatherScreen: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var viewModel: WeatherViewModel
    @State private var foregroundReload: any ForegroundReload = AppForegroundReload()
    @State private var reloadID = 0
    private let onClose: () -> Void

    init(viewModel: WeatherViewModel, onClose: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onClose = onClose
    }

    var body: some View {
        WeatherView(viewModel: viewModel, onClose: onClose, onReload: reload)
            .task(id: reloadID) {
                if reloadID == 0 {
                    await viewModel.reloadIfEmpty()
                } else {
                    await viewModel.reload()
                }
            }
            .onChange(of: scenePhase) { _, phase in
                foregroundReload.handle(phase) {
                    if !viewModel.isLoading { reload() }
                }
            }
    }

    private func reload() {
        reloadID += 1
    }
}

#Preview {
    let model = AreaWeatherModel(area: "Tokyo", weather: .sample())
    WeatherScreen(viewModel: WeatherViewModel(model: model, service: MockWeatherService()), onClose: {})
}
