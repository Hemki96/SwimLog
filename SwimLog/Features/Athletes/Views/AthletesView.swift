import SwiftUI
import SwiftData

struct AthletesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var athletes: [Athlete]
    @State private var showingNewAthlete = false
    @State private var searchText = ""
    
    var filteredAthletes: [Athlete] {
        if searchText.isEmpty {
            return athletes
        } else {
            return athletes.filter { athlete in
                athlete.name.localizedCaseInsensitiveContains(searchText) ||
                athlete.team?.name.localizedCaseInsensitiveContains(searchText) ?? false
            }
        }
    }
    
    var body: some View {
        NavigationSplitView {
            List {
                ForEach(filteredAthletes) { athlete in
                    NavigationLink(value: athlete) {
                        AthleteRowView(athlete: athlete)
                    }
                }
                .onDelete(perform: deleteAthletes)
            }
            .navigationTitle("Athleten")
            .searchable(text: $searchText, prompt: "Athlet suchen...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingNewAthlete = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewAthlete) {
                NewAthleteView()
            }
        } detail: {
            Text("Athlet auswählen")
                .foregroundColor(.secondary)
        }
        .navigationDestination(for: Athlete.self) { athlete in
            AthleteDetailView(athlete: athlete)
        }
    }
    
    private func deleteAthletes(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(filteredAthletes[index])
            }
        }
    }
}

struct AthleteRowView: View {
    let athlete: Athlete
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(athlete.name)
                    .font(.headline)
                Spacer()
                if let team = athlete.team {
                    Text(team.name)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            
            HStack {
                Text("Alter: \(athlete.age)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if let discipline = athlete.primaryDiscipline {
                    Text(discipline)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    AthletesView()
        .modelContainer(for: Athlete.self, inMemory: true)
}
