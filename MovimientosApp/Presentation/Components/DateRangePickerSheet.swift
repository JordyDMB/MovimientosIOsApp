import SwiftUI

/// Hoja reutilizable para elegir un rango de fechas.
struct DateRangePickerSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var from: Date
    @State private var to: Date

    let onApply: (Date, Date) -> Void
    let onClear: () -> Void

    init(
        initialFrom: Date?,
        initialTo: Date?,
        onApply: @escaping (Date, Date) -> Void,
        onClear: @escaping () -> Void
    ) {
        let now = Date()
        let defaultFrom = Calendar.current.date(byAdding: .day, value: -30, to: now) ?? now
        _from = State(initialValue: initialFrom ?? defaultFrom)
        _to = State(initialValue: initialTo ?? now)
        self.onApply = onApply
        self.onClear = onClear
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Desde", selection: $from, displayedComponents: .date)
                DatePicker("Hasta", selection: $to, displayedComponents: .date)
            }
            .navigationTitle("Rango de fechas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Limpiar") {
                        onClear()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Aplicar") {
                        onApply(min(from, to), max(from, to))
                        dismiss()
                    }
                }
            }
        }
    }
}
