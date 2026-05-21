import SwiftUI

/// Estado de carga reutilizable.
struct LoadingStateView: View {
    var message: String = "Cargando…"

    var body: some View {
        ProgressView(message)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
