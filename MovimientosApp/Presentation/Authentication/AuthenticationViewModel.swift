import Observation

/// Estado y lógica de la pantalla de autenticación biométrica.
@Observable
final class AuthenticationViewModel {
    /// Estados posibles del flujo de acceso.
    enum State: Equatable {
        case authenticating
        case authenticated
        case failed(message: String)
        case unavailable(message: String)
    }

    private(set) var state: State = .authenticating

    private let service: BiometricAuthenticating

    init(service: BiometricAuthenticating = BiometricAuthService()) {
        self.service = service
    }

    /// Lanza la autenticación biométrica y actualiza el estado según el resultado.
    func authenticate() async {
        state = .authenticating
        let result = await service.authenticate(
            reason: "Confirma tu identidad para ver tus movimientos")

        switch result {
        case .success:
            state = .authenticated
        case .failed:
            state = .failed(message: "No se pudo verificar tu identidad. Inténtalo de nuevo.")
        case .canceled:
            state = .failed(message: "Autenticación cancelada. Inténtalo de nuevo.")
        case .unavailable(let reason):
            state = .unavailable(message: reason)
        }
    }
}
