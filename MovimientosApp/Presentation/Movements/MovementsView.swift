import SwiftUI

/// Pantalla principal: lista de movimientos paginada con scroll infinito.
struct MovementsView: View {
    @State private var viewModel = MovementsViewModel()

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Movimientos")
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
                        MovementRow(movement: movement)
                            .onAppear {
                                Task { await viewModel.loadNextPageIfNeeded(currentItem: movement) }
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

/// Fila básica de movimiento. Se reemplaza por el componente Card en FE-07.
private struct MovementRow: View {
    let movement: Movement

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(movement.counterpartyName)
                Text(movement.date, format: .dateTime.day().month().year())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(movement.amount, format: .currency(code: movement.currency))
                .font(.body.weight(.medium))
        }
        .padding(.vertical, 4)
    }
}
