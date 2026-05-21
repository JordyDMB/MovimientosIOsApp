/// Acceso a los movimientos de cuenta, independiente de la fuente de datos.
///
/// La capa de presentación depende de esta abstracción, no de la implementación
/// concreta (red), lo que permite sustituirla por un doble de prueba.
protocol MovementRepositoryProtocol {
    /// Devuelve una página de movimientos agrupados por fecha.
    func fetchMovements(query: MovementsQuery) async throws -> PagedResult<Movement>

    /// Devuelve el detalle de un movimiento por su identificador.
    func fetchMovementDetail(id: Int) async throws -> MovementDetail
}
