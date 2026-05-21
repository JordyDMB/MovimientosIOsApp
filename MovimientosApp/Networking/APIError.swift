import Foundation

/// Errores tipados de la capa de red.
enum APIError: Error, Equatable {
    /// No hay conexión o el servidor no respondió.
    case unreachable
    /// El servidor respondió con un código de estado fuera del rango 2xx.
    case server(statusCode: Int)
    /// El recurso solicitado no existe (404).
    case notFound
    /// La respuesta no se pudo decodificar.
    case decoding
}

extension APIError {
    /// Mensaje legible para mostrar al usuario.
    var userMessage: String {
        switch self {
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

/// Traduce cualquier error a un mensaje legible para el usuario.
func userFacingMessage(for error: Error) -> String {
    (error as? APIError)?.userMessage ?? "Ocurrió un error inesperado."
}
