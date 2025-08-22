import SwiftUI
import SwiftData

struct EditTeamView: View {
    let team: Team
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var description: String
    @State private var ageGroup: String
    @State private var level: TeamLevel
    
    let ageGroups = ["U10", "U12", "U14", "U16", "U18", "U20", "Senioren", "Masters"]
    
    init(team: Team) {
        self.team = team
        _name = State(initialValue: team.name)
        _description = State(initialValue: team.teamDescription ?? "")
        _ageGroup = State(initialValue: team.ageGroup ?? "")
        _level = State(initialValue: team.level)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Team-Daten") {
                    TextField("Team-Name", text: $name)
                    
                    TextField("Beschreibung", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                    
                    Picker("Altersgruppe", selection: $ageGroup) {
                        Text("Keine Angabe").tag("")
                        ForEach(ageGroups, id: \.self) { group in
                            Text(group).tag(group)
                        }
                    }
                    
                    Picker("Level", selection: $level) {
                        ForEach(TeamLevel.allCases, id: \.self) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }
                }
                
                Section("Athleten (\(team.athletes.count))") {
                    ForEach(team.athletes) { athlete in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(athlete.name)
                                    .font(.headline)
                                Text("\(athlete.age) Jahre")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Button("Entfernen") {
                                removeAthleteFromTeam(athlete)
                            }
                            .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("Team bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Speichern") {
                        saveTeam()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func saveTeam() {
        team.name = name
        team.teamDescription = description.isEmpty ? nil : description
        team.ageGroup = ageGroup.isEmpty ? nil : ageGroup
        team.level = level
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error saving team: \(error)")
        }
    }
    
    private func removeAthleteFromTeam(_ athlete: Athlete) {
        athlete.team = nil
        
        do {
            try modelContext.save()
        } catch {
            print("Error removing athlete from team: \(error)")
        }
    }
}

#Preview {
    EditTeamView(team: Team(name: "Competitive Team", level: .competitive))
        .modelContainer(for: Team.self, inMemory: true)
}
