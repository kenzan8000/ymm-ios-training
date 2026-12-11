import SwiftUI

/// The weather list: a row for each area, a progress indicator during the first load, and an empty state with Reload.
struct WeatherListView: View {
    private let viewModel: WeatherListViewModel
    private let onSelect: (AreaWeatherModel) -> Void

    init(viewModel: WeatherListViewModel, onSelect: @escaping (AreaWeatherModel) -> Void = { _ in }) {
        self.viewModel = viewModel
        self.onSelect = onSelect
    }

    var body: some View {
        List(viewModel.rows) { row in
            Button { onSelect(row) } label: {
                WeatherListRow(model: row)
            }
            .tint(.primary)
        }
        .refreshable { await viewModel.load() }
        .overlay { overlay }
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

    @ViewBuilder private var overlay: some View {
        if viewModel.rows.isEmpty {
            switch viewModel.phase {
            case .idle, .loading:
                ProgressView()
                    .controlSize(.large)
            case .loaded:
                ContentUnavailableView {
                    Label("No Weather", systemImage: "cloud.slash")
                } description: {
                    Text("Reload to try getting the forecasts again.")
                } actions: {
                    Button("Reload") { Task { await viewModel.load() } }
                }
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

#Preview("Rows") {
    WeatherListView(viewModel: WeatherListViewModel(service: MockWeatherService(), rows: AreaWeatherModel.samples))
}

#Preview("Loading") {
    WeatherListView(viewModel: WeatherListViewModel(service: MockWeatherService(), phase: .loading))
}

#Preview("Empty") {
    WeatherListView(viewModel: WeatherListViewModel(service: MockWeatherService(), phase: .loaded))
}

#Preview("Unknown error") {
    WeatherListView(viewModel: WeatherListViewModel(
        service: MockWeatherService(),
        rows: AreaWeatherModel.samples,
        error: .unknown,
        phase: .loaded
    ))
}

#Preview("Invalid parameter") {
    WeatherListView(viewModel: WeatherListViewModel(
        service: MockWeatherService(),
        rows: AreaWeatherModel.samples,
        error: .invalidParameter,
        phase: .loaded
    ))
}

#Preview("Large text") {
    WeatherListView(viewModel: WeatherListViewModel(service: MockWeatherService(), rows: AreaWeatherModel.samples))
        .dynamicTypeSize(.accessibility3)
}
