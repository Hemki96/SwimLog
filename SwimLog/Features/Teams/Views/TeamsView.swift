import SwiftUI
import SwiftData

struct TeamsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var teams: [Team]
    @State private var showingNewTeam = false
    @State private var searchText = ""
    
    var filteredTeams: [Team] {
        if searchText.isEmpty {
            return teams
        } else {
            return teams.filter { team in
                team.name.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationSplitView {
            List {
                ForEach(filteredTeams) { team in
                    NavigationLink(value: team) {
                        TeamRowView(team: team)
                    }
                }
                .onDelete(perform: deleteTeams)
            }
            .navigationTitle("Teams")
            .searchable(text: $searchText, prompt: "Team suchen...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingNewTeam = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewTeam) {
                NewTeamView()
            }
        } detail: {
            Text("Team auswählen")
                .foregroundColor(.secondary)
        }
        .navigationDestination(for: Team.self) { team in
            TeamDetailView(team: team)
        }
    }
    
    private func deleteTeams(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(filteredTeams[index])
            }
        }
    }
}

struct TeamRowView: View {
    let team: Team
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(team.name)
                    .font(.headline)
                
                Spacer()
                
                Text("\(team.athletes.count) Athleten")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if let description = team.teamDescription, !description.isEmpty {
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            HStack {
                if let ageGroup = team.ageGroup {
                    Text(ageGroup)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Spacer()
                
                Text(team.level.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    TeamsView()
        .modelContainer(for: Team.self, inMemory: true)
}
