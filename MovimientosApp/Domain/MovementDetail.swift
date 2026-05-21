import Foundation

/// Detalle completo de un movimiento. A diferencia de `Movement`, no incluye
/// bucket de agrupación: el detalle se consulta de forma individual.
struct MovementDetail: Identifiable, Equatable {
    let id: Int
    let date: Date
    let counterpartyName: String
    let description: String
    let reference: String
    let amount: Decimal
    let currency: String
    let status: String
    let direction: MovementDirection
}
