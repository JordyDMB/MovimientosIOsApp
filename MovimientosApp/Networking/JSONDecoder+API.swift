import Foundation

extension JSONDecoder {
    /// Decoder configurado para las respuestas del API.
    ///
    /// El backend (.NET) serializa las fechas como `DateTime` sin zona horaria y
    /// con fracción de segundo variable (ej. `2026-05-20T15:27:29.2089033`).
    /// Se toman los primeros 19 caracteres (`yyyy-MM-ddTHH:mm:ss`) y se descarta
    /// la fracción, que no se necesita para mostrar ni agrupar.
    static func apiDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let raw = try container.decode(String.self)
            guard let date = APIDateParsing.formatter.date(from: String(raw.prefix(19))) else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Formato de fecha no reconocido: \(raw)")
            }
            return date
        }
        return decoder
    }
}

/// Espacio de nombres para el formateador de fechas del API.
private enum APIDateParsing {
    static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return formatter
    }()
}
