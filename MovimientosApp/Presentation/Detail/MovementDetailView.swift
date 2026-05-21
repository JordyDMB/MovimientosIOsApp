import SwiftUI

/// Pantalla de detalle de un movimiento. Consulta `/movements/{id}` al aparecer.
struct MovementDetailView: View {
    @State private var viewModel: MovementDetailViewModel

    init(movementID: Int) {
        _viewModel = State(initialValue: MovementDetailViewModel(movementID: movementID))
    }

    var body: some View {
        content
            .navigationTitle("Detalle")
            .navigationBarTitleDisplayMode(.inline)
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView("Cargando detalle…")
        case .loaded(let detail):
            detailList(detail)
        case .failed(let message):
            VStack(spacing: 16) {
                Text(message)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button("Reintentar") {
                    Task { await viewModel.load() }
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(32)
        }
    }

    private func detailList(_ detail: MovementDetail) -> some View {
        List {
            row("Contraparte", detail.counterpartyName)
            row("Descripción", detail.description)
            row("Referencia", detail.reference)
            row("Monto", detail.amount.formatted(.currency(code: detail.currency)))
            row("Estado", detail.status)
            row("Tipo", detail.direction == .credito ? "Crédito" : "Débito")
            row("Fecha", detail.date.formatted(date: .long, time: .shortened))
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer(minLength: 16)
            Text(value)
                .multilineTextAlignment(.trailing)
        }
    }
}
