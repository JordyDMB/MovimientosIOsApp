import LocalAuthentication

/// Resultado de un intento de autenticación biométrica.
enum BiometricResult: Equatable {
    case success
    case failed
    case canceled
    case unavailable(reason: String)
}

/// Abstracción de la autenticación biométrica (permite sustituirla en pruebas).
protocol BiometricAuthenticating {
    func authenticate(reason: String) async -> BiometricResult
}

/// Implementación sobre `LocalAuthentication` (Face ID / Touch ID).
struct BiometricAuthService: BiometricAuthenticating {
    func authenticate(reason: String) async -> BiometricResult {
        let context = LAContext()
        var policyError: NSError?

        // El dispositivo debe tener biometría disponible y configurada.
        guard context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics, error: &policyError) else {
            return .unavailable(reason: Self.unavailableMessage(for: policyError))
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
            return success ? .success : .failed
        } catch let error as LAError {
            switch error.code {
            case .userCancel, .systemCancel, .appCancel:
                return .canceled
            case .biometryNotAvailable, .biometryNotEnrolled, .passcodeNotSet:
                return .unavailable(reason: Self.unavailableMessage(for: error as NSError))
            default:
                return .failed
            }
        } catch {
            return .failed
        }
    }

    /// Mensaje legible para los casos en que la biometría no está disponible.
    private static func unavailableMessage(for error: NSError?) -> String {
        switch error.flatMap({ LAError.Code(rawValue: $0.code) }) {
        case .biometryNotEnrolled:
            return "No tienes biometría configurada. Actívala en Ajustes para continuar."
        case .passcodeNotSet:
            return "Configura un código de acceso en el dispositivo para usar la biometría."
        default:
            return "La biometría no está disponible en este dispositivo."
        }
    }
}
