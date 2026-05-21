import SwiftUI

/// Pantalla principal: lista de movimientos paginada con scroll infinito.
struct MovementsView: View {
    @State private var viewModel = MovementsViewModel()

    var body: some View {
        @Bindable var viewModel = viewModel
        NavigationStack {
            VStack(spacing: 0) {
                SearchBar(text: $viewModel.searchText)
                    .padding(.horizontal)
                    .padding(.top, 8)

                FilterTabs(selection: $viewModel.selectedFilter)
                    .padding(.horizontal)
                    .padding(.vertical, 8)

                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle("Movimientos")
            .navigationDestination(for: Int.self) { movementID in
                MovementDetailView(movementID: movementID)
            }
        }
        .task {
            if viewModel.loadState == .idle {
                await viewModel.loadInitial()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.loadState {
        case .idle, .loading:
            ProgressView("Cargando movimientos…")
        case .failed(let message):
            retryableMessage(message)
        case .loaded:
            if viewModel.isEmpty {
                Text("No hay movimientos para mostrar.")
                    .foregroundStyle(.secondary)
            } else {
                movementsList
            }
        }
    }

    private var movementsList: some View {
        List {
            ForEach(viewModel.sections) { section in
                Section(section.label) {
                    ForEach(section.movements) { movement in
                        NavigationLink(value: movement.id) {
                            MovementCard(
                                movement: movement,
                                isArchived: viewModel.isArchived(movement))
                        }
                        .onAppear {
                            Task { await viewModel.loadNextPageIfNeeded(currentItem: movement) }
                        }
                        .swipeActions(edge: .trailing) {
                            Button {
                                viewModel.toggleArchive(movement)
                            } label: {
                                Label(
                                    viewModel.isArchived(movement) ? "Desarchivar" : "Archivar",
                                    systemImage: viewModel.isArchived(movement)
                                        ? "tray.and.arrow.up" : "archivebox")
                            }
                            .tint(viewModel.isArchived(movement) ? .orange : .blue)
                        }
                    }
                }
            }

            if viewModel.isLoadingNextPage {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.refresh()
        }
    }

    private func retryableMessage(_ message: String) -> some View {
        VStack(spacing: 16) {
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Reintentar") {
                Task { await viewModel.loadInitial() }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(32)
    }
}
