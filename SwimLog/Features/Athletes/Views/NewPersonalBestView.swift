import SwiftUI
import SwiftData

struct NewPersonalBestView: View {
    let athlete: Athlete
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var discipline = "Freistil"
    @State private var distance = 50
    @State private var time = ""
    @State private var date = Date()
    @State private var notes = ""
    
    let disciplines = ["Freistil", "Rücken", "Brust", "Schmetterling", "Lagen"]
    let distances = [25, 50, 100, 200, 400, 800, 1500]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Disziplin") {
                    Picker("Disziplin", selection: $discipline) {
                        ForEach(disciplines, id: \.self) { discipline in
                            Text(discipline).tag(discipline)
                        }
                    }
                    
                    Picker("Distanz", selection: $distance) {
                        ForEach(distances, id: \.self) { distance in
                            Text("\(distance)m").tag(distance)
                        }
                    }
                }
                
                Section("Zeit") {
                    TextField("Zeit (z.B. 1:23.45)", text: $time)
                        .keyboardType(.numbersAndPunctuation)
                    
                    DatePicker("Datum", selection: $date, displayedComponents: .date)
                }
                
                Section("Notizen") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle("Neuer Personal Best")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Speichern") {
                        savePersonalBest()
                    }
                    .disabled(time.isEmpty)
                }
            }
        }
    }
    
    private func savePersonalBest() {
        let pbString = "\(distance)m \(discipline): \(time)"
        athlete.personalBests.append(pbString)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error saving personal best: \(error)")
        }
    }
}

#Preview {
    NewPersonalBestView(athlete: Athlete(name: "Max Mustermann", age: 16, primaryDiscipline: "Freistil"))
        .modelContainer(for: Athlete.self, inMemory: true)
}
