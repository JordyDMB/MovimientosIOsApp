import SwiftUI

/// Pantalla principal: lista de movimientos paginada con scroll infinito.
struct MovementsView: View {
    @State private var viewModel = MovementsViewModel()
    @State private var showingDatePicker = false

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
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.selectedFilter = .archivados
                    } label: {
                        Label("Archivo", systemImage: "archivebox")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingDatePicker = true
                    } label: {
                        Label("Calendario", systemImage: "calendar")
                    }
                }
            }
            .sheet(isPresented: $showingDatePicker) {
                DateRangePickerSheet(
                    initialFrom: viewModel.dateFrom,
                    initialTo: viewModel.dateTo,
                    onApply: { from, to in
                        Task { await viewModel.applyDateRange(from: from, to: to) }
                    },
                    onClear: {
                        Task { await viewModel.clearDateRange() }
                    })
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
            LoadingStateView(message: "Cargando movimientos…")
        case .failed(let message):
            ErrorStateView(message: message) {
                Task { await viewModel.loadInitial() }
            }
        case .loaded:
            if viewModel.isEmpty {
                EmptyStateView(
                    title: "Sin movimientos",
                    message: "No hay movimientos para el filtro seleccionado.")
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
}
