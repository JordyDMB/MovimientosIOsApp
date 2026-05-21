/// Resultado paginado genérico con su metadata de paginación.
struct PagedResult<Item> {
    let items: [Item]
    let currentPage: Int
    let pageSize: Int
    let totalRecords: Int
    /// Indica si existen más páginas por cargar (guía el scroll infinito).
    let hasMore: Bool
}
