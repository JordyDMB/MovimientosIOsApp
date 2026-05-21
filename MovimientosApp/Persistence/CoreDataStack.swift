import CoreData

/// Stack de Core Data de la app.
///
/// El modelo se define por código (sin archivo `.xcdatamodeld`): para una única
/// entidad mantiene todo en Swift, versionable y sin formato binario aparte.
final class CoreDataStack {
    static let shared = CoreDataStack()

    private let container: NSPersistentContainer

    private init() {
        container = NSPersistentContainer(
            name: "Movimientos",
            managedObjectModel: CoreDataStack.makeModel())
        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Core Data no pudo cargar el store: \(error)")
            }
        }
    }

    /// Contexto principal, para usarse desde el hilo principal.
    var viewContext: NSManagedObjectContext { container.viewContext }

    /// Construye el modelo: una entidad `ArchivedMovement` con el snapshot
    /// completo del movimiento (decisión D3).
    private static func makeModel() -> NSManagedObjectModel {
        let entity = NSEntityDescription()
        entity.name = "ArchivedMovement"
        entity.managedObjectClassName = NSStringFromClass(ArchivedMovementEntity.self)
        entity.properties = [
            makeAttribute("id", .integer64),
            makeAttribute("date", .date),
            makeAttribute("counterpartyName", .string),
            makeAttribute("detail", .string),
            makeAttribute("reference", .string),
            makeAttribute("amount", .decimal),
            makeAttribute("currency", .string),
            makeAttribute("status", .string),
            makeAttribute("direction", .string),
            makeAttribute("groupKey", .integer64),
            makeAttribute("groupLabel", .string),
            makeAttribute("archivedAt", .date)
        ]

        let model = NSManagedObjectModel()
        model.entities = [entity]
        return model
    }

    private static func makeAttribute(
        _ name: String,
        _ type: NSAttributeDescription.AttributeType
    ) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.type = type
        attribute.isOptional = false
        return attribute
    }
}
