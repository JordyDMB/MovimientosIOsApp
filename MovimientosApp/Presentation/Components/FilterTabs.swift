import SwiftUI

/// Tabs reutilizables para elegir el filtro de visualización de los movimientos.
struct FilterTabs: View {
    @Binding var selection: MovementFilter

    var body: some View {
        Picker("Filtro", selection: $selection) {
            ForEach(MovementFilter.allCases) { filter in
                Text(filter.title).tag(filter)
            }
        }
        .pickerStyle(.segmented)
    }
}
