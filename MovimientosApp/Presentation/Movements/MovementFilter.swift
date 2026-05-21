/// Filtro de visualización de la lista de movimientos.
enum MovementFilter: String, CaseIterable, Identifiable {
    case todos = "Todos"
    case archivados = "Archivados"
    case desarchivados = "Desarchivados"

    var id: String { rawValue }
    var title: String { rawValue }
}
