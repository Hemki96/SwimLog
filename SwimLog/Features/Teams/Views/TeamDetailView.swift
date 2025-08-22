import SwiftUI
import SwiftData

struct TeamDetailView: View {
    let team: Team
    @State private var showingEditSheet = false
    @State private var showingAddAthlete = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(team.name)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            if let ageGroup = team.ageGroup {
                                Text(ageGroup)
                                    .font(.title3)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        Button(action: { showingEditSheet = true }) {
                            Image(systemName: "pencil")
                                .font(.title2)
                        }
                    }
                    
                    HStack {
                        Label(team.level.rawValue, systemImage: "flag")
                        Spacer()
                        Label("\(team.athletes.count) Athleten", systemImage: "person.3")
                    }
                    .foregroundColor(.secondary)
                    
                    if let description = team.teamDescription, !description.isEmpty {
                        Text(description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Athletes
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Athleten")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Spacer()
                        
                        Button(action: { showingAddAthlete = true }) {
                            Image(systemName: "person.badge.plus")
                                .foregroundColor(.blue)
                        }
                    }
                    
                    if team.athletes.isEmpty {
                        Text("Noch keine Athleten im Team")
                            .foregroundColor(.secondary)
                            .italic()
                    } else {
                        ForEach(team.athletes) { athlete in
                            AthleteRowView(athlete: athlete)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Team Statistics
                VStack(alignment: .leading, spacing: 12) {
                    Text("Team-Statistiken")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        StatCard(title: "Durchschnittsalter", value: "\(averageAge)")
                        StatCard(title: "Hauptdisziplinen", value: "\(primaryDisciplines.count)")
                        StatCard(title: "Sessions", value: "\(totalSessions)")
                        StatCard(title: "Anwesenheit", value: String(format: "%.1f%%", attendanceRate))
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            .padding()
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingEditSheet) {
            EditTeamView(team: team)
        }
        .sheet(isPresented: $showingAddAthlete) {
            AddAthleteToTeamView(team: team)
        }
    }
    
    private var averageAge: Int {
        guard !team.athletes.isEmpty else { return 0 }
        let totalAge = team.athletes.reduce(0) { $0 + $1.age }
        return totalAge / team.athletes.count
    }
    
    private var primaryDisciplines: Set<String> {
        Set(team.athletes.compactMap { $0.primaryDiscipline })
    }
    
    private var totalSessions: Int {
        team.athletes.reduce(0) { $0 + $1.sessions.count }
    }
    
    private var attendanceRate: Double {
        // This would need to be calculated from actual attendance data
        // For now, returning a placeholder
        return 85.0
    }
}

struct StatCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title2)
                .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
    }
}

#Preview {
    NavigationView {
        TeamDetailView(team: Team(name: "Competitive Team", level: .competitive))
    }
    .modelContainer(for: Team.self, inMemory: true)
}
