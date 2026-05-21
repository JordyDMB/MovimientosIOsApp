import CoreData

/// Objeto gestionado por Core Data que guarda el snapshot completo de un
/// movimiento archivado (decisión D3).
@objc(ArchivedMovementEntity)
final class ArchivedMovementEntity: NSManagedObject {
    @NSManaged var id: Int64
    @NSManaged var date: Date
    @NSManaged var counterpartyName: String
    @NSManaged var detail: String
    @NSManaged var reference: String
    @NSManaged var amount: NSDecimalNumber
    @NSManaged var currency: String
    @NSManaged var status: String
    @NSManaged var direction: String
    @NSManaged var groupKey: Int64
    @NSManaged var groupLabel: String
    @NSManaged var archivedAt: Date
}

extension ArchivedMovementEntity {
    /// Reconstruye la entidad de dominio a partir del snapshot guardado.
    func toDomain() -> Movement {
        Movement(
            id: Int(id),
            date: date,
            counterpartyName: counterpartyName,
            description: detail,
            reference: reference,
            amount: amount.decimalValue,
            currency: currency,
            status: status,
            direction: MovementDirection(rawValue: direction) ?? .debito,
            group: MovementGroup(key: Int(groupKey), label: groupLabel))
    }
}
