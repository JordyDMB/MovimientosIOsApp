import Foundation

/// Cliente HTTP genérico basado en async/await y `URLSession`.
struct APIClient {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder

    init(baseURL: URL = APIConfiguration.baseURL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = .apiDecoder()
    }

    /// Realiza un GET sobre `path` y decodifica la respuesta JSON.
    /// - Throws: `APIError` según el fallo (red, estado HTTP o decodificación).
    func get<Response: Decodable>(
        path: String,
        queryItems: [URLQueryItem] = []
    ) async throws -> Response {
        guard var components = URLComponents(string: baseURL.absoluteString + path) else {
            throw APIError.unreachable
        }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else {
            throw APIError.unreachable
        }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw APIError.unreachable
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.unreachable
        }
        switch http.statusCode {
        case 200...299:
            break
        case 404:
            throw APIError.notFound
        default:
            throw APIError.server(statusCode: http.statusCode)
        }

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }
}
