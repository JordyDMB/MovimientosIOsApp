/// Sección de la lista de movimientos: un bloque de movimientos consecutivos
/// que comparten el mismo bucket de agrupación (regla D1).
struct MovementSection: Identifiable {
    let key: Int
    let label: String
    var movements: [Movement]

    var id: Int { key }
}

extension Array where Element == Movement {
    /// Agrupa los movimientos consecutivos por su bucket.
    ///
    /// La lista llega ordenada por fecha descendente y con el bucket ya calculado
    /// por el backend, así que cada bucket forma un único bloque contiguo. Las
    /// secciones sin movimientos simplemente no se generan (D2).
    func groupedIntoSections() -> [MovementSection] {
        var sections: [MovementSection] = []
        for movement in self {
            if !sections.isEmpty,
               sections[sections.count - 1].key == movement.group.key {
                sections[sections.count - 1].movements.append(movement)
            } else {
                sections.append(MovementSection(
                    key: movement.group.key,
                    label: movement.group.label,
                    movements: [movement]))
            }
        }
        return sections
    }
}
