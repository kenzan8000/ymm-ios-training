import SwiftUI

struct WeatherListScreen: View {
    @State private var viewModel: WeatherListViewModel
    private let onSelect: (AreaWeather) -> Void

    init(viewModel: WeatherListViewModel, onSelect: @escaping (AreaWeather) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onSelect = onSelect
    }

    var body: some View {
        WeatherListView(viewModel: viewModel, onSelect: onSelect)
            .task {
                await viewModel.load()
            }
    }
}

#Preview {
    WeatherListScreen(viewModel: WeatherListViewModel(service: MockWeatherService()), onSelect: { _ in })
}
