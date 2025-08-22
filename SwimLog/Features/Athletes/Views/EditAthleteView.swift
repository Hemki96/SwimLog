import SwiftUI
import SwiftData

struct EditAthleteView: View {
    let athlete: Athlete
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var age: Int
    @State private var selectedTeam: Team?
    @State private var primaryDiscipline: String
    @State private var notes: String
    
    @Query private var teams: [Team]
    
    let disciplines = ["Freistil", "Rücken", "Brust", "Schmetterling", "Lagen", "Staffel"]
    
    init(athlete: Athlete) {
        self.athlete = athlete
        _name = State(initialValue: athlete.name)
        _age = State(initialValue: athlete.age)
        _selectedTeam = State(initialValue: athlete.team)
        _primaryDiscipline = State(initialValue: athlete.primaryDiscipline ?? "Freistil")
        _notes = State(initialValue: athlete.notes ?? "")
    }
    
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
                
                Section("Personal Bests") {
                    ForEach(athlete.personalBests, id: \.self) { pb in
                        HStack {
                            Text(pb)
                            Spacer()
                            Button("Löschen") {
                                deletePersonalBest(pb)
                            }
                            .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("Athlet bearbeiten")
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
        athlete.name = name
        athlete.age = age
        athlete.primaryDiscipline = primaryDiscipline
        athlete.notes = notes.isEmpty ? nil : notes
        athlete.team = selectedTeam
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error saving athlete: \(error)")
        }
    }
    
    private func deletePersonalBest(_ pb: String) {
        athlete.personalBests.removeAll { $0 == pb }
        
        do {
            try modelContext.save()
        } catch {
            print("Error deleting personal best: \(error)")
        }
    }
}

#Preview {
    EditAthleteView(athlete: Athlete(name: "Max Mustermann", age: 16, primaryDiscipline: "Freistil"))
        .modelContainer(for: Athlete.self, inMemory: true)
}
