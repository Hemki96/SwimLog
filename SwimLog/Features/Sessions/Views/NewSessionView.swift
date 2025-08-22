import SwiftUI
import SwiftData

struct NewSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @Query private var teams: [Team]
    
    let modelContext: ModelContext
    let onSessionCreated: (Session) -> Void
    
    @State private var title = ""
    @State private var selectedDate = Date()
    @State private var selectedTeam: Team?
    @State private var location = ""
    @State private var durationHours = 1
    @State private var durationMinutes = 30
    @State private var sessionLoad: Double = 0
    @State private var notes = ""
    
    @State private var showingTeamPicker = false
    
    var body: some View {
        NavigationStack {
            Form {
                basicInfoSection
                teamAndLocationSection
                durationAndLoadSection
                notesSection
            }
            .navigationTitle("Neue Trainingseinheit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Erstellen") {
                        createSession()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
    
    private var basicInfoSection: some View {
        Section("Grundinformationen") {
            TextField("Titel der Trainingseinheit", text: $title)
                .textInputAutocapitalization(.words)
            
            DatePicker("Datum und Uhrzeit", selection: $selectedDate)
                .datePickerStyle(.compact)
        }
    }
    
    private var teamAndLocationSection: some View {
        Section("Team und Ort") {
            if !teams.isEmpty {
                HStack {
                    Text("Team")
                    Spacer()
                    Button(selectedTeam?.name ?? "Auswählen") {
                        showingTeamPicker = true
                    }
                    .foregroundColor(selectedTeam == nil ? .blue : .primary)
                }
            }
            
            TextField("Trainingsort (optional)", text: $location)
                .textInputAutocapitalization(.words)
        }
    }
    
    private var durationAndLoadSection: some View {
        Section("Training") {
            HStack {
                Text("Dauer")
                Spacer()
                
                HStack {
                    Picker("Stunden", selection: $durationHours) {
                        ForEach(0...5, id: \.self) { hour in
                            Text("\(hour)h").tag(hour)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 80)
                    
                    Picker("Minuten", selection: $durationMinutes) {
                        ForEach(0...59, id: \.self) { minute in
                            Text("\(minute)m").tag(minute)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 80)
                }
            }
            
            HStack {
                Text("Session Load")
                Spacer()
                
                TextField("0", value: $sessionLoad, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 80)
            }
        }
    }
    
    private var notesSection: some View {
        Section("Notizen") {
            TextField("Zusätzliche Informationen...", text: $notes, axis: .vertical)
                .lineLimit(3...6)
        }
    }
    
    private func createSession() {
        let totalDurationInSeconds = TimeInterval(durationHours * 3600 + durationMinutes * 60)
        
        let session = Session(
            date: selectedDate,
            title: title.trimmingCharacters(in: .whitespaces),
            location: location.trimmingCharacters(in: .whitespaces).isEmpty ? nil : location.trimmingCharacters(in: .whitespaces),
            duration: totalDurationInSeconds,
            sessionLoad: sessionLoad > 0 ? sessionLoad : nil,
            notes: notes.trimmingCharacters(in: .whitespaces).isEmpty ? nil : notes.trimmingCharacters(in: .whitespaces),
            team: selectedTeam
        )
        
        modelContext.insert(session)
        
        do {
            try modelContext.save()
            onSessionCreated(session)
            dismiss()
        } catch {
            print("Error creating session: \(error)")
        }
    }
}

// Team Picker Sheet
extension NewSessionView {
    private var teamPickerSheet: some View {
        NavigationStack {
            List {
                Button("Kein Team") {
                    selectedTeam = nil
                    showingTeamPicker = false
                }
                .foregroundColor(selectedTeam == nil ? .blue : .primary)
                
                ForEach(teams) { team in
                    Button(team.name) {
                        selectedTeam = team
                        showingTeamPicker = false
                    }
                    .foregroundColor(selectedTeam?.id == team.id ? .blue : .primary)
                }
            }
            .navigationTitle("Team auswählen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        showingTeamPicker = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    NewSessionView(modelContext: ModelContext(try! ModelContainer(for: Session.self, Team.self)), onSessionCreated: { _ in })
}
