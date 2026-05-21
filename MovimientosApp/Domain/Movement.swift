import Foundation

/// Sentido de un movimiento respecto a la cuenta.
enum MovementDirection: String {
    /// Entrada de dinero a la cuenta.
    case credito = "Credito"
    /// Salida de dinero de la cuenta.
    case debito = "Debito"
}

extension MovementDirection {
    /// Crea el sentido desde su valor textual; si no se reconoce, usa débito.
    init(safeRawValue raw: String) {
        self = MovementDirection(rawValue: raw) ?? .debito
    }
}

/// Bucket de agrupación por fecha, calculado por el backend (regla D1).
struct MovementGroup: Equatable {
    /// Clave de orden: 0 = Hoy, 1 = Esta semana … (mayor = más antiguo).
    let key: Int
    /// Etiqueta del encabezado de sección (ej. "Hoy", "Marzo 2026").
    let label: String
}

/// Movimiento de cuenta tal como se muestra en el listado.
struct Movement: Identifiable, Equatable {
    let id: Int
    let date: Date
    let counterpartyName: String
    let description: String
    let reference: String
    let amount: Decimal
    let currency: String
    let status: String
    let direction: MovementDirection
    /// Bucket de agrupación al que pertenece este movimiento.
    let group: MovementGroup
}
