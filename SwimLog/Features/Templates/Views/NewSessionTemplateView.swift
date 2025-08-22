import SwiftUI
import SwiftData

struct NewSessionTemplateView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var description = ""
    @State private var category = ""
    @State private var estimatedDuration = 60
    @State private var selectedSets: [SetTemplate] = []
    
    @Query private var setTemplates: [SetTemplate]
    
    let categories = ["Warm-up", "Technik", "Ausdauer", "Sprint", "Kraft", "Regeneration"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Template-Daten") {
                    TextField("Template-Name", text: $name)
                    
                    TextField("Beschreibung", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                    
                    Picker("Kategorie", selection: $category) {
                        Text("Keine Kategorie").tag("")
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    
                    Stepper("Geschätzte Dauer: \(estimatedDuration) min", value: $estimatedDuration, in: 15...240, step: 15)
                }
                
                Section("Sets") {
                    ForEach(setTemplates) { setTemplate in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(setTemplate.name)
                                    .font(.headline)
                                if let distance = setTemplate.distance {
                                    Text("\(distance)m")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            if selectedSets.contains(setTemplate) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedSets.contains(setTemplate) {
                                selectedSets.removeAll { $0.id == setTemplate.id }
                            } else {
                                selectedSets.append(setTemplate)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Neues Session-Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Speichern") {
                        saveTemplate()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func saveTemplate() {
        let template = SessionTemplate(
            name: name,
            templateDescription: description.isEmpty ? nil : description,
            category: category.isEmpty ? nil : category,
            estimatedDuration: estimatedDuration,
            sets: selectedSets
        )
        
        modelContext.insert(template)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error saving session template: \(error)")
        }
    }
}

#Preview {
    NewSessionTemplateView()
        .modelContainer(for: SessionTemplate.self, inMemory: true)
}
