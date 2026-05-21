import SwiftUI

/// Estado vacío reutilizable.
struct EmptyStateView: View {
    var title: String
    var message: String
    var systemImage: String = "tray"

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            Text(message)
        }
    }
}
