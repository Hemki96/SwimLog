import SwiftUI
import SwiftData

struct AddAthleteToTeamView: View {
    let team: Team
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Query private var athletes: [Athlete]
    
    var availableAthletes: [Athlete] {
        athletes.filter { $0.team == nil || $0.team?.id == team.id }
    }
    
    var body: some View {
        NavigationView {
            List {
                Section("Verfügbare Athleten") {
                    ForEach(availableAthletes) { athlete in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(athlete.name)
                                    .font(.headline)
                                Text("\(athlete.age) Jahre")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if athlete.team?.id == team.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            } else {
                                Button("Hinzufügen") {
                                    addAthleteToTeam(athlete)
                                }
                                .foregroundColor(.blue)
                            }
                        }
                    }
                }
                
                if team.athletes.isEmpty {
                    Section {
                        Text("Noch keine Athleten im Team")
                            .foregroundColor(.secondary)
                            .italic()
                    }
                } else {
                    Section("Aktuelle Team-Mitglieder") {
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
            }
            .navigationTitle("Athleten verwalten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fertig") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func addAthleteToTeam(_ athlete: Athlete) {
        athlete.team = team
        
        do {
            try modelContext.save()
        } catch {
            print("Error adding athlete to team: \(error)")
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
    AddAthleteToTeamView(team: Team(name: "Competitive Team", level: .competitive))
        .modelContainer(for: Team.self, inMemory: true)
}
