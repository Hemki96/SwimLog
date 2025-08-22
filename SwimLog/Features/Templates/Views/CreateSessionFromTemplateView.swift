import SwiftUI
import SwiftData

struct CreateSessionFromTemplateView: View {
    let template: SessionTemplate
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var sessionTitle = ""
    @State private var sessionDate = Date()
    @State private var sessionDescription = ""
    @State private var selectedAthletes: Set<Athlete> = []
    
    @Query private var athletes: [Athlete]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Session-Daten") {
                    TextField("Session-Titel", text: $sessionTitle)
                    
                    DatePicker("Datum", selection: $sessionDate, displayedComponents: [.date, .hourAndMinute])
                    
                    TextField("Beschreibung", text: $sessionDescription, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Athleten") {
                    ForEach(athletes) { athlete in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(athlete.name)
                                    .font(.headline)
                                if let team = athlete.team {
                                    Text(team.name)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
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
                
                Section("Template-Übersicht") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Template: \(template.name)")
                            .font(.headline)
                        
                        if let description = template.templateDescription {
                            Text(description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Text("\(template.sets.count) Sets • \(template.estimatedDuration) min")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Session erstellen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Erstellen") {
                        createSession()
                    }
                    .disabled(sessionTitle.isEmpty || selectedAthletes.isEmpty)
                }
            }
            .onAppear {
                sessionTitle = template.name
                sessionDescription = template.templateDescription ?? ""
            }
        }
    }
    
    private func createSession() {
        let session = template.createSession(from: sessionDate)
        session.title = sessionTitle
        session.sessionDescription = sessionDescription.isEmpty ? nil : sessionDescription
        
        // Add selected athletes to session
        for athlete in selectedAthletes {
            session.athlete = athlete
        }
        
        modelContext.insert(session)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error creating session from template: \(error)")
        }
    }
}

#Preview {
    CreateSessionFromTemplateView(template: SessionTemplate(name: "Warm-up Session"))
        .modelContainer(for: SessionTemplate.self, inMemory: true)
}
