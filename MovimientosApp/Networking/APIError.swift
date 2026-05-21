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
