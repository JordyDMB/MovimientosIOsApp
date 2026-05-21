import SwiftUI

/// Vista raíz de la app: muestra el acceso por biometría y, una vez superado,
/// el módulo de movimientos.
struct RootView: View {
    @State private var isAuthenticated = false

    var body: some View {
        if isAuthenticated {
            MovementsView()
        } else {
            AuthenticationView(onAuthenticated: { isAuthenticated = true })
        }
    }
}
