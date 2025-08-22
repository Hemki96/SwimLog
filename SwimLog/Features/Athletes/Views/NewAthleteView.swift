import SwiftUI
import SwiftData

struct NewAthleteView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var age = 16
    @State private var selectedTeam: Team?
    @State private var primaryDiscipline = "Freistil"
    @State private var notes = ""
    
    @Query private var teams: [Team]
    
    let disciplines = ["Freistil", "Rücken", "Brust", "Schmetterling", "Lagen", "Staffel"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Persönliche Daten") {
                    TextField("Name", text: $name)
                    
                    Stepper("Alter: \(age)", value: $age, in: 8...99)
                    
                    Picker("Hauptdisziplin", selection: $primaryDiscipline) {
                        ForEach(disciplines, id: \.self) { discipline in
                            Text(discipline).tag(discipline)
                        }
                    }
                }
                
                Section("Team") {
                    Picker("Team", selection: $selectedTeam) {
                        Text("Kein Team").tag(nil as Team?)
                        ForEach(teams) { team in
                            Text(team.name).tag(team as Team?)
                        }
                    }
                }
                
                Section("Notizen") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("Neuer Athlet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Speichern") {
                        saveAthlete()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func saveAthlete() {
        let athlete = Athlete(
            name: name,
            age: age,
            primaryDiscipline: primaryDiscipline,
            notes: notes.isEmpty ? nil : notes,
            team: selectedTeam
        )
        
        modelContext.insert(athlete)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error saving athlete: \(error)")
        }
    }
}

#Preview {
    NewAthleteView()
        .modelContainer(for: Athlete.self, inMemory: true)
}
