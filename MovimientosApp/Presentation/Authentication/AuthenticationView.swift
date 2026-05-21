import SwiftUI

/// Pantalla de acceso por biometría. Bloquea el resto de la app hasta que la
/// autenticación sea exitosa.
struct AuthenticationView: View {
    @State private var viewModel = AuthenticationViewModel()

    /// Se invoca una vez que la autenticación es exitosa.
    let onAuthenticated: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.shield")
                .font(.system(size: 64))
                .foregroundStyle(.tint)

            Text("Movimientos")
                .font(.title.bold())

            content
        }
        .padding(32)
        .task {
            // Lanza la biometría automáticamente al abrir la app.
            if case .authenticating = viewModel.state {
                await viewModel.authenticate()
            }
        }
        .onChange(of: viewModel.state) { _, state in
            if state == .authenticated {
                onAuthenticated()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .authenticating, .authenticated:
            ProgressView("Verificando identidad…")
        case .failed(let message):
            statusMessage(message, systemImage: "exclamationmark.triangle")
            retryButton
        case .unavailable(let message):
            statusMessage(message, systemImage: "lock.slash")
            retryButton
        }
    }

    private func statusMessage(_ message: String, systemImage: String) -> some View {
        Label(message, systemImage: systemImage)
            .multilineTextAlignment(.center)
            .foregroundStyle(.secondary)
    }

    private var retryButton: some View {
        Button("Reintentar") {
            Task { await viewModel.authenticate() }
        }
        .buttonStyle(.borderedProminent)
    }
}
