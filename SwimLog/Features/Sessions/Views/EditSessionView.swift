import SwiftUI
import SwiftData

struct EditSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var session: Session
    let modelContext: ModelContext
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Grundinformationen") {
                    TextField("Titel", text: $session.title)
                        .textInputAutocapitalization(.words)
                    
                    DatePicker("Datum und Uhrzeit", selection: $session.date)
                        .datePickerStyle(.compact)
                }
                
                Section("Details") {
                    TextField("Ort", text: Binding(
                        get: { session.location ?? "" },
                        set: { session.location = $0.isEmpty ? nil : $0 }
                    ))
                    .textInputAutocapitalization(.words)
                    
                    TextField("Session Load", value: Binding(
                        get: { session.sessionLoad ?? 0 },
                        set: { session.sessionLoad = $0 == 0 ? nil : $0 }
                    ), format: .number)
                    .keyboardType(.decimalPad)
                }
                
                Section("Notizen") {
                    TextField("Notizen", text: Binding(
                        get: { session.notes ?? "" },
                        set: { session.notes = $0.isEmpty ? nil : $0 }
                    ), axis: .vertical)
                    .lineLimit(3...6)
                }
            }
            .navigationTitle("Session bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        saveSession()
                    }
                }
            }
        }
    }
    
    private func saveSession() {
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error saving session: \(error)")
        }
    }
}
