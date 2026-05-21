import Observation

/// Estado y lógica de la pantalla de detalle de un movimiento.
@Observable
final class MovementDetailViewModel {
    enum State: Equatable {
        case loading
        case loaded(MovementDetail)
        case failed(message: String)
    }

    private(set) var state: State = .loading

    private let movementID: Int
    private let repository: MovementRepositoryProtocol

    init(movementID: Int, repository: MovementRepositoryProtocol = MovementRemoteRepository()) {
        self.movementID = movementID
        self.repository = repository
    }

    /// Consulta el detalle del movimiento al API.
    func load() async {
        state = .loading
        do {
            let detail = try await repository.fetchMovementDetail(id: movementID)
            state = .loaded(detail)
        } catch {
            state = .failed(message: userFacingMessage(for: error))
        }
    }
}
