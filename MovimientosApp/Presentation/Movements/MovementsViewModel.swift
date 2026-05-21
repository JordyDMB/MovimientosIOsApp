import Foundation
import Observation

/// Estado y lógica de la pantalla de movimientos: carga inicial, paginación,
/// scroll infinito, búsqueda, archivado y filtros.
@Observable
final class MovementsViewModel {
    /// Estado de la carga principal de la lista.
    enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case failed(message: String)
    }

    private(set) var movements: [Movement] = []
    private(set) var loadState: LoadState = .idle
    private(set) var isLoadingNextPage = false

    /// Texto de búsqueda. Al cambiar dispara una nueva consulta con debounce.
    var searchText: String = "" {
        didSet {
            guard searchText != oldValue else { return }
            scheduleSearch()
        }
    }

    /// Filtro de visualización seleccionado.
    var selectedFilter: MovementFilter = .todos

    /// Rango de fechas del filtro (botón Calendario). `nil` = últimos 30 días.
    private(set) var dateFrom: Date?
    private(set) var dateTo: Date?

    /// Ids de los movimientos archivados localmente.
    private(set) var archivedIDs: Set<Int> = []
    /// Snapshots de los movimientos archivados (fuente del tab "Archivados").
    private(set) var archivedMovements: [Movement] = []

    private let pageSize = 20
    /// Cuántos items antes del final disparan la carga de la siguiente página.
    private let prefetchThreshold = 5

    private var currentPage = 0
    private var hasMore = false
    private var searchTask: Task<Void, Never>?
    private let repository: MovementRepositoryProtocol
    private let archiveStore: ArchivedMovementStoring

    init(
        repository: MovementRepositoryProtocol = MovementRemoteRepository(),
        archiveStore: ArchivedMovementStoring = ArchivedMovementStore()
    ) {
        self.repository = repository
        self.archiveStore = archiveStore
        refreshArchived()
    }

    /// Movimientos a mostrar según el filtro seleccionado (decisión D3):
    /// - Todos: la lista del API.
    /// - Archivados: los snapshots de Core Data.
    /// - Desarchivados: la lista del API menos los archivados.
    var displayedMovements: [Movement] {
        switch selectedFilter {
        case .todos:
            return movements
        case .archivados:
            return archivedMovements
        case .desarchivados:
            return movements.filter { !archivedIDs.contains($0.id) }
        }
    }

    /// `true` cuando la carga terminó y el filtro actual no tiene movimientos.
    var isEmpty: Bool {
        loadState == .loaded && displayedMovements.isEmpty
    }

    /// Los movimientos visibles agrupados en secciones por fecha (regla D1).
    var sections: [MovementSection] {
        displayedMovements.groupedIntoSections()
    }

    /// Carga el primer bloque de movimientos (últimos 30 días por defecto).
    func loadInitial() async {
        loadState = .loading
        do {
            let result = try await fetchPage(1)
            movements = result.items
            currentPage = result.currentPage
            hasMore = result.hasMore
            loadState = .loaded
        } catch {
            loadState = .failed(message: Self.message(for: error))
        }
    }

    /// Recarga desde la primera página sin ocultar la lista (pull to refresh).
    func refresh() async {
        do {
            let result = try await fetchPage(1)
            movements = result.items
            currentPage = result.currentPage
            hasMore = result.hasMore
            loadState = .loaded
            refreshArchived()
        } catch {
            loadState = .failed(message: Self.message(for: error))
        }
    }

    /// Carga la siguiente página cuando el usuario se acerca al final de la lista.
    func loadNextPageIfNeeded(currentItem: Movement) async {
        guard loadState == .loaded, hasMore, !isLoadingNextPage else { return }
        guard let index = movements.firstIndex(where: { $0.id == currentItem.id }),
              index >= movements.count - prefetchThreshold else { return }

        isLoadingNextPage = true
        defer { isLoadingNextPage = false }
        do {
            let result = try await fetchPage(currentPage + 1)
            movements.append(contentsOf: result.items)
            currentPage = result.currentPage
            hasMore = result.hasMore
        } catch {
            // Se conserva lo ya cargado; el siguiente desplazamiento reintenta.
        }
    }

    /// Indica si un movimiento está archivado.
    func isArchived(_ movement: Movement) -> Bool {
        archivedIDs.contains(movement.id)
    }

    /// Archiva o desarchiva un movimiento y refresca el estado local.
    func toggleArchive(_ movement: Movement) {
        if archivedIDs.contains(movement.id) {
            archiveStore.unarchive(id: movement.id)
        } else {
            archiveStore.archive(movement)
        }
        refreshArchived()
    }

    /// Aplica un rango de fechas y recarga la lista.
    func applyDateRange(from: Date, to: Date) async {
        dateFrom = from
        dateTo = to
        await loadInitial()
    }

    /// Quita el rango de fechas (vuelve al comportamiento por defecto) y recarga.
    func clearDateRange() async {
        dateFrom = nil
        dateTo = nil
        await loadInitial()
    }

    /// Relee desde Core Data la lista y los ids de archivados.
    private func refreshArchived() {
        archivedMovements = archiveStore.archivedMovements()
        archivedIDs = Set(archivedMovements.map { $0.id })
    }

    /// Reprograma la búsqueda con debounce: espera a que el usuario deje de
    /// escribir antes de consultar el API.
    private func scheduleSearch() {
        searchTask?.cancel()
        searchTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            await self?.loadInitial()
        }
    }

    private func fetchPage(_ page: Int) async throws -> PagedResult<Movement> {
        let trimmed = searchText.trimmingCharacters(in: .whitespaces)
        return try await repository.fetchMovements(
            query: MovementsQuery(
                page: page,
                pageSize: pageSize,
                dateFrom: dateFrom,
                dateTo: dateTo,
                search: trimmed.isEmpty ? nil : trimmed))
    }

    /// Traduce un error técnico a un mensaje legible para el usuario.
    private static func message(for error: Error) -> String {
        guard let apiError = error as? APIError else {
            return "Ocurrió un error inesperado."
        }
        switch apiError {
        case .unreachable:
            return "No se pudo conectar con el servidor. Revisa tu conexión."
        case .server(let code):
            return "El servidor respondió con un error (\(code))."
        case .notFound:
            return "No se encontró la información solicitada."
        case .decoding:
            return "La respuesta del servidor no se pudo procesar."
        }
    }
}
