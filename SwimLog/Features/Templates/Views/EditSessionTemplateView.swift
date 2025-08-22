import SwiftUI
import SwiftData

struct EditSessionTemplateView: View {
    let template: SessionTemplate
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var description: String
    @State private var category: String
    @State private var estimatedDuration: Int
    @State private var selectedSets: [SetTemplate]
    
    @Query private var setTemplates: [SetTemplate]
    
    let categories = ["Warm-up", "Technik", "Ausdauer", "Sprint", "Kraft", "Regeneration"]
    
    init(template: SessionTemplate) {
        self.template = template
        _name = State(initialValue: template.name)
        _description = State(initialValue: template.templateDescription ?? "")
        _category = State(initialValue: template.category ?? "")
        _estimatedDuration = State(initialValue: template.estimatedDuration)
        _selectedSets = State(initialValue: template.sets)
    }
    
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
            .navigationTitle("Template bearbeiten")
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
        template.name = name
        template.templateDescription = description.isEmpty ? nil : description
        template.category = category.isEmpty ? nil : category
        template.estimatedDuration = estimatedDuration
        template.sets = selectedSets
        template.updatedAt = Date()
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error saving session template: \(error)")
        }
    }
}

#Preview {
    EditSessionTemplateView(template: SessionTemplate(name: "Warm-up Session"))
        .modelContainer(for: SessionTemplate.self, inMemory: true)
}
