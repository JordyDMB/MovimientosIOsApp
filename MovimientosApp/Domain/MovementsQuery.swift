import Foundation

/// Parámetros para consultar el listado de movimientos.
struct MovementsQuery {
    var page: Int = 1
    var pageSize: Int = 20
    /// Inicio del rango de fechas. Si es `nil`, el backend usa los últimos 30 días.
    var dateFrom: Date?
    /// Fin del rango de fechas. Si es `nil`, el backend usa la fecha actual.
    var dateTo: Date?
    /// Texto a buscar en nombre, descripción o referencia.
    var search: String?
}
