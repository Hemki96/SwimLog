import SwiftUI
import SwiftData

struct NewTeamView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var description = ""
    @State private var ageGroup = ""
    @State private var level = TeamLevel.competitive
    @State private var selectedAthletes: Set<Athlete> = []
    
    @Query private var athletes: [Athlete]
    
    let ageGroups = ["U10", "U12", "U14", "U16", "U18", "U20", "Senioren", "Masters"]
    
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
                
                Section("Athleten") {
                    ForEach(athletes.filter { $0.team == nil }) { athlete in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(athlete.name)
                                    .font(.headline)
                                Text("\(athlete.age) Jahre")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if selectedAthletes.contains(athlete) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedAthletes.contains(athlete) {
                                selectedAthletes.remove(athlete)
                            } else {
                                selectedAthletes.insert(athlete)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Neues Team")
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
        let team = Team(
            name: name,
            teamDescription: description.isEmpty ? nil : description,
            ageGroup: ageGroup.isEmpty ? nil : ageGroup,
            level: level
        )
        
        // Add selected athletes to team
        for athlete in selectedAthletes {
            athlete.team = team
        }
        
        modelContext.insert(team)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error saving team: \(error)")
        }
    }
}

#Preview {
    NewTeamView()
        .modelContainer(for: Team.self, inMemory: true)
}
