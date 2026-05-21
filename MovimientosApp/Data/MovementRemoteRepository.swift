import Foundation

/// Implementación de `MovementRepositoryProtocol` contra el API REST.
struct MovementRemoteRepository: MovementRepositoryProtocol {
    private let client: APIClient

    init(client: APIClient = APIClient()) {
        self.client = client
    }

    func fetchMovements(query: MovementsQuery) async throws -> PagedResult<Movement> {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: String(query.page)),
            URLQueryItem(name: "pageSize", value: String(query.pageSize))
        ]
        if let search = query.search, !search.isEmpty {
            queryItems.append(URLQueryItem(name: "search", value: search))
        }
        if let dateFrom = query.dateFrom {
            queryItems.append(URLQueryItem(
                name: "dateFrom", value: Self.queryDateFormatter.string(from: dateFrom)))
        }
        if let dateTo = query.dateTo {
            queryItems.append(URLQueryItem(
                name: "dateTo", value: Self.queryDateFormatter.string(from: dateTo)))
        }

        let dto: PagedResultDTO<MovementDTO> = try await client.get(
            path: "/api/movements", queryItems: queryItems)

        return PagedResult(
            items: dto.items.map { $0.toDomain() },
            currentPage: dto.currentPage,
            pageSize: dto.pageSize,
            totalRecords: dto.totalRecords,
            hasMore: dto.hasMore)
    }

    func fetchMovementDetail(id: Int) async throws -> MovementDetail {
        let dto: MovementDetailDTO = try await client.get(path: "/api/movements/\(id)")
        return dto.toDomain()
    }

    /// Formatea las fechas del filtro como `yyyy-MM-dd` para el query string.
    private static let queryDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
