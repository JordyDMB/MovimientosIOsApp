import SwiftUI

/// Vista raíz de la app: muestra el acceso por biometría y, una vez superado,
/// el módulo de movimientos.
struct RootView: View {
    @State private var isAuthenticated = false

    var body: some View {
        if isAuthenticated {
            // Placeholder temporal — la pantalla de movimientos se construye en FE-05.
            Text("Movimientos")
                .font(.largeTitle)
        } else {
            AuthenticationView(onAuthenticated: { isAuthenticated = true })
        }
    }
}
