import SwiftUI

/// Tarjeta reutilizable que representa un movimiento dentro de la lista.
struct MovementCard: View {
    let movement: Movement
    /// Marca visualmente la fila cuando el movimiento está archivado.
    var isArchived: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            // Indicador visual de que la fila admite swipe.
            Image(systemName: "arrow.left.arrow.right")
                .font(.caption2)
                .foregroundStyle(.tertiary)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(movement.counterpartyName)
                        .font(.body.weight(.medium))
                    if isArchived {
                        Image(systemName: "archivebox.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                            .accessibilityLabel("Archivado")
                    }
                }
                Text(movement.date, format: .dateTime.day().month().hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 4) {
                Text(amountText)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(amountColor)
                Text(movement.status)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 6)
    }

    /// Monto con signo según el sentido del movimiento.
    private var amountText: String {
        let formatted = movement.amount.formatted(.currency(code: movement.currency))
        let sign = movement.direction == .credito ? "+" : "-"
        return sign + formatted
    }

    /// Verde para entradas de dinero; color neutro para salidas.
    private var amountColor: Color {
        movement.direction == .credito ? .green : .primary
    }
}
