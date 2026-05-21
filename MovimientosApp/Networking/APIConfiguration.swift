import Foundation

/// Configuración de red de la aplicación.
enum APIConfiguration {
    /// URL base del API REST de movimientos.
    ///
    /// El backend corre localmente sobre HTTP; `localhost` es alcanzable tanto
    /// desde el simulador como desde la Mac. En un dispositivo físico habría que
    /// reemplazarlo por la IP de la Mac en la red local.
    static let baseURL = URL(string: "http://localhost:5090")!
}
