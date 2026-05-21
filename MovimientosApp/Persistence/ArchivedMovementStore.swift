import CoreData

/// Acceso a los movimientos archivados localmente.
protocol ArchivedMovementStoring {
    /// Archiva un movimiento guardando su snapshot completo.
    func archive(_ movement: Movement)
    /// Quita un movimiento del archivo.
    func unarchive(id: Int)
    /// Identificadores de todos los movimientos archivados.
    func archivedIDs() -> Set<Int>
    /// Todos los movimientos archivados, como entidades de dominio.
    func archivedMovements() -> [Movement]
}

/// Implementación de `ArchivedMovementStoring` sobre Core Data.
final class ArchivedMovementStore: ArchivedMovementStoring {
    private let context: NSManagedObjectContext
    private let entityName = "ArchivedMovement"

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }

    func archive(_ movement: Movement) {
        // Evita duplicados si el movimiento ya estaba archivado.
        guard fetchEntity(id: movement.id) == nil else { return }

        let entity = ArchivedMovementEntity(context: context)
        entity.id = Int64(movement.id)
        entity.date = movement.date
        entity.counterpartyName = movement.counterpartyName
        entity.detail = movement.description
        entity.reference = movement.reference
        entity.amount = NSDecimalNumber(decimal: movement.amount)
        entity.currency = movement.currency
        entity.status = movement.status
        entity.direction = movement.direction.rawValue
        entity.groupKey = Int64(movement.group.key)
        entity.groupLabel = movement.group.label
        entity.archivedAt = Date()
        save()
    }

    func unarchive(id: Int) {
        guard let entity = fetchEntity(id: id) else { return }
        context.delete(entity)
        save()
    }

    func archivedIDs() -> Set<Int> {
        Set(fetchAll().map { Int($0.id) })
    }

    func archivedMovements() -> [Movement] {
        let request = NSFetchRequest<ArchivedMovementEntity>(entityName: entityName)
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        let results = (try? context.fetch(request)) ?? []
        return results.map { $0.toDomain() }
    }

    // MARK: - Privado

    private func fetchAll() -> [ArchivedMovementEntity] {
        let request = NSFetchRequest<ArchivedMovementEntity>(entityName: entityName)
        return (try? context.fetch(request)) ?? []
    }

    private func fetchEntity(id: Int) -> ArchivedMovementEntity? {
        let request = NSFetchRequest<ArchivedMovementEntity>(entityName: entityName)
        request.predicate = NSPredicate(format: "id == %d", id)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    private func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            context.rollback()
        }
    }
}
