import SwiftUI

struct WeatherListScreen: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var viewModel: WeatherListViewModel
    @State private var foregroundReload: any ForegroundReload
    private let onSelect: (AreaWeatherModel) -> Void

    init(
        viewModel: WeatherListViewModel,
        foregroundReload: any ForegroundReload,
        onSelect: @escaping (AreaWeatherModel) -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        _foregroundReload = State(initialValue: foregroundReload)
        self.onSelect = onSelect
    }

    var body: some View {
        WeatherListView(viewModel: viewModel, onSelect: onSelect)
            .task {
                await viewModel.loadIfIdle()
            }
            .onChange(of: scenePhase) { _, phase in
                foregroundReload.handle(phase) {
                    Task { await viewModel.load() }
                }
            }
    }
}

#Preview {
    WeatherListScreen(
        viewModel: WeatherListViewModel(service: MockWeatherService()),
        foregroundReload: ListForegroundReload(isWeatherScreenOpen: { false }),
        onSelect: { _ in }
    )
}
