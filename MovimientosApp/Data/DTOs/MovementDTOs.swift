import Foundation

/// Respuesta paginada genérica del API.
struct PagedResultDTO<Item: Decodable>: Decodable {
    let items: [Item]
    let currentPage: Int
    let pageSize: Int
    let totalRecords: Int
    let hasMore: Bool
}

/// Movimiento tal como lo devuelve el listado del API.
struct MovementDTO: Decodable {
    let id: Int
    let date: Date
    let counterpartyName: String
    let description: String
    let reference: String
    let amount: Decimal
    let currency: String
    let status: String
    let direction: String
    let groupKey: Int
    let groupLabel: String
}

/// Detalle de un movimiento devuelto por el API.
struct MovementDetailDTO: Decodable {
    let id: Int
    let date: Date
    let counterpartyName: String
    let description: String
    let reference: String
    let amount: Decimal
    let currency: String
    let status: String
    let direction: String
}

extension MovementDTO {
    /// Convierte el DTO del listado en la entidad de dominio.
    func toDomain() -> Movement {
        Movement(
            id: id,
            date: date,
            counterpartyName: counterpartyName,
            description: description,
            reference: reference,
            amount: amount,
            currency: currency,
            status: status,
            direction: MovementDirection(rawValue: direction) ?? .debito,
            group: MovementGroup(key: groupKey, label: groupLabel))
    }
}

extension MovementDetailDTO {
    /// Convierte el DTO de detalle en la entidad de dominio.
    func toDomain() -> MovementDetail {
        MovementDetail(
            id: id,
            date: date,
            counterpartyName: counterpartyName,
            description: description,
            reference: reference,
            amount: amount,
            currency: currency,
            status: status,
            direction: MovementDirection(rawValue: direction) ?? .debito)
    }
}
