import SwiftUI
import SwiftData
import Charts

struct AthleteDetailView: View {
    let athlete: Athlete
    @State private var showingEditSheet = false
    @State private var showingNewPB = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(athlete.name)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            if let team = athlete.team {
                                Text(team.name)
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
                        Label("\(athlete.age) Jahre", systemImage: "person")
                        Spacer()
                        if let discipline = athlete.primaryDiscipline {
                            Label(discipline, systemImage: "figure.pool.swim")
                        }
                    }
                    .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Personal Bests
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Personal Bests")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Spacer()
                        
                        Button(action: { showingNewPB = true }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                        }
                    }
                    
                    if athlete.personalBests.isEmpty {
                        Text("Noch keine Personal Bests eingetragen")
                            .foregroundColor(.secondary)
                            .italic()
                    } else {
                        ForEach(athlete.personalBests, id: \.self) { pb in
                            PersonalBestRow(pb: pb)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Recent Sessions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Letzte Sessions")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    if athlete.sessions.isEmpty {
                        Text("Noch keine Sessions")
                            .foregroundColor(.secondary)
                            .italic()
                    } else {
                        ForEach(Array(athlete.sessions.prefix(5))) { session in
                            SessionRowView(session: session)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Notes
                if let notes = athlete.notes, !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Notizen")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text(notes)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingEditSheet) {
            EditAthleteView(athlete: athlete)
        }
        .sheet(isPresented: $showingNewPB) {
            NewPersonalBestView(athlete: athlete)
        }
    }
}

struct PersonalBestRow: View {
    let pb: String
    
    var body: some View {
        HStack {
            Text(pb)
                .font(.body)
            
            Spacer()
            
            Image(systemName: "trophy.fill")
                .foregroundColor(.yellow)
        }
        .padding(.vertical, 4)
    }
}



#Preview {
    NavigationView {
        AthleteDetailView(athlete: Athlete(name: "Max Mustermann", age: 16, primaryDiscipline: "Freistil"))
    }
    .modelContainer(for: Athlete.self, inMemory: true)
}
