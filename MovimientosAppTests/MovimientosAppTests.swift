import Foundation
import Testing
@testable import MovimientosApp

/// Pruebas mínimas que demuestran que la arquitectura es testeable: el ViewModel
/// y el mapeo se prueban de forma aislada inyectando dobles de prueba.
@MainActor
struct MovimientosAppTests {

    // MARK: - Dobles de prueba

    /// Repositorio en memoria: demuestra que `MovementRepositoryProtocol`
    /// es sustituible y que el ViewModel no depende de la red para probarse.
    @MainActor
    struct MockMovementRepository: MovementRepositoryProtocol {
        var pages: [PagedResult<Movement>]

        func fetchMovements(query: MovementsQuery) async throws -> PagedResult<Movement> {
            pages[query.page - 1]
        }

        func fetchMovementDetail(id: Int) async throws -> MovementDetail {
            throw APIError.notFound
        }
    }

    /// Almacén de archivados en memoria, sin Core Data.
    @MainActor
    final class MockArchiveStore: ArchivedMovementStoring {
        private var items: [Movement] = []

        func archive(_ movement: Movement) { items.append(movement) }
        func unarchive(id: Int) { items.removeAll { $0.id == id } }
        func archivedIDs() -> Set<Int> { Set(items.map(\.id)) }
        func archivedMovements() -> [Movement] { items }
    }

    // MARK: - Helpers

    static func makeMovement(id: Int) -> Movement {
        Movement(
            id: id,
            date: Date(),
            counterpartyName: "Cliente \(id)",
            description: "Movimiento de prueba",
            reference: "REF-\(id)",
            amount: 10,
            currency: "USD",
            status: "Cobrado",
            direction: .credito,
            group: MovementGroup(key: 0, label: "Hoy"))
    }

    static func makePage(
        ids: ClosedRange<Int>,
        currentPage: Int,
        hasMore: Bool
    ) -> PagedResult<Movement> {
        PagedResult(
            items: ids.map(makeMovement(id:)),
            currentPage: currentPage,
            pageSize: 20,
            totalRecords: 40,
            hasMore: hasMore)
    }

    // MARK: - Tests

    @Test func loadInitialCargaLaPrimeraPagina() async {
        let repo = MockMovementRepository(
            pages: [Self.makePage(ids: 1...20, currentPage: 1, hasMore: true)])
        let viewModel = MovementsViewModel(repository: repo, archiveStore: MockArchiveStore())

        await viewModel.loadInitial()

        #expect(viewModel.loadState == .loaded)
        #expect(viewModel.movements.count == 20)
    }

    @Test func scrollInfinitoAgregaLaSiguientePagina() async {
        let repo = MockMovementRepository(pages: [
            Self.makePage(ids: 1...20, currentPage: 1, hasMore: true),
            Self.makePage(ids: 21...40, currentPage: 2, hasMore: false)
        ])
        let viewModel = MovementsViewModel(repository: repo, archiveStore: MockArchiveStore())

        await viewModel.loadInitial()
        await viewModel.loadNextPageIfNeeded(currentItem: viewModel.movements[19])

        #expect(viewModel.movements.count == 40)
    }

    @Test func archivarYDesarchivarActualizaElEstado() async {
        let repo = MockMovementRepository(
            pages: [Self.makePage(ids: 1...5, currentPage: 1, hasMore: false)])
        let viewModel = MovementsViewModel(repository: repo, archiveStore: MockArchiveStore())
        await viewModel.loadInitial()
        let movement = viewModel.movements[0]

        viewModel.toggleArchive(movement)
        #expect(viewModel.isArchived(movement))

        viewModel.toggleArchive(movement)
        #expect(!viewModel.isArchived(movement))
    }

    @Test func dtoSeMapeaADominio() {
        let dto = MovementDTO(
            id: 7,
            date: Date(),
            counterpartyName: "Ana",
            description: "Pago",
            reference: "REF-7",
            amount: 99.5,
            currency: "USD",
            status: "Cobrado",
            direction: "Credito",
            groupKey: 1,
            groupLabel: "Esta semana")

        let movement = dto.toDomain()

        #expect(movement.id == 7)
        #expect(movement.direction == .credito)
        #expect(movement.group.label == "Esta semana")
    }
}
