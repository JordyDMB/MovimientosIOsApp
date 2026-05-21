import Foundation
import Observation

/// Estado y lógica de la pantalla de movimientos: carga inicial, paginación,
/// scroll infinito, búsqueda y archivado.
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

    /// Filtro de visualización seleccionado (la lógica de cruce se aplica en FE-11).
    var selectedFilter: MovementFilter = .todos

    /// Ids de los movimientos archivados localmente.
    private(set) var archivedIDs: Set<Int> = []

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
        self.archivedIDs = archiveStore.archivedIDs()
    }

    /// `true` cuando la carga terminó correctamente y no hay movimientos.
    var isEmpty: Bool {
        loadState == .loaded && movements.isEmpty
    }

    /// Los movimientos agrupados en secciones por fecha (regla D1).
    var sections: [MovementSection] {
        movements.groupedIntoSections()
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
        archivedIDs = archiveStore.archivedIDs()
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
