import SwiftUI

struct WeatherScreen: View {
    @State private var viewModel: WeatherViewModel
    private let onClose: () -> Void

    init(viewModel: WeatherViewModel, onClose: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onClose = onClose
    }

    var body: some View {
        WeatherView(viewModel: viewModel, onClose: onClose)
            .navigationBarBackButtonHidden()
    }
}

#Preview {
    NavigationStack {
        WeatherScreen(viewModel: WeatherViewModel(service: MockWeatherService()), onClose: {})
    }
}
