import SwiftUI
import SwiftData

struct EditSetTemplateView: View {
    let template: SetTemplate
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var description: String
    @State private var distance: Int?
    @State private var stroke: String
    @State private var repetitions: Int
    @State private var restInterval: Int?
    @State private var targetTime: TimeInterval?
    @State private var intensity: TrainingIntensity
    @State private var showingTimeInput = false
    @State private var timeString: String
    
    let strokes = ["Freistil", "Rücken", "Brust", "Schmetterling", "Lagen"]
    let distances = [25, 50, 100, 200, 400, 800, 1500]
    
    init(template: SetTemplate) {
        self.template = template
        _name = State(initialValue: template.name)
        _description = State(initialValue: template.setDescription ?? "")
        _distance = State(initialValue: template.distance)
        _stroke = State(initialValue: template.stroke ?? "")
        _repetitions = State(initialValue: template.repetitions)
        _restInterval = State(initialValue: template.restInterval)
        _targetTime = State(initialValue: template.targetTime)
        _intensity = State(initialValue: template.intensity)
        _timeString = State(initialValue: "")
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Set-Daten") {
                    TextField("Set-Name", text: $name)
                    
                    TextField("Beschreibung", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                    
                    Picker("Distanz", selection: $distance) {
                        Text("Keine Distanz").tag(nil as Int?)
                        ForEach(distances, id: \.self) { distance in
                            Text("\(distance)m").tag(distance as Int?)
                        }
                    }
                    
                    Picker("Schwimmart", selection: $stroke) {
                        Text("Keine Angabe").tag("")
                        ForEach(strokes, id: \.self) { stroke in
                            Text(stroke).tag(stroke)
                        }
                    }
                    
                    Stepper("Wiederholungen: \(repetitions)x", value: $repetitions, in: 1...20)
                }
                
                Section("Zeit & Pause") {
                    HStack {
                        Text("Pause")
                        Spacer()
                        TextField("Sekunden", value: $restInterval, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                        Text("s")
                    }
                    
                    HStack {
                        Text("Zielzeit")
                        Spacer()
                        Button(timeString.isEmpty ? "Zeit eingeben" : timeString) {
                            showingTimeInput = true
                        }
                        .foregroundColor(timeString.isEmpty ? .blue : .primary)
                    }
                }
                
                Section("Intensität") {
                    Picker("Intensität", selection: $intensity) {
                        ForEach(TrainingIntensity.allCases, id: \.self) { intensity in
                            Text(intensity.rawValue).tag(intensity)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Set-Template bearbeiten")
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
            .sheet(isPresented: $showingTimeInput) {
                TimeInputView(timeString: $timeString, targetTime: $targetTime)
            }
            .onAppear {
                if let targetTime = template.targetTime {
                    timeString = formatTime(targetTime)
                }
            }
        }
    }
    
    private func saveTemplate() {
        template.name = name
        template.setDescription = description.isEmpty ? nil : description
        template.distance = distance
        template.stroke = stroke.isEmpty ? nil : stroke
        template.repetitions = repetitions
        template.restInterval = restInterval
        template.targetTime = targetTime
        template.intensity = intensity
        template.updatedAt = Date()
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error saving set template: \(error)")
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let milliseconds = Int((time.truncatingRemainder(dividingBy: 1)) * 100)
        
        if minutes > 0 {
            return String(format: "%d:%02d.%02d", minutes, seconds, milliseconds)
        } else {
            return String(format: "%d.%02d", seconds, milliseconds)
        }
    }
}

#Preview {
    EditSetTemplateView(template: SetTemplate(name: "Warm-up Set", distance: 100, stroke: "Freistil"))
        .modelContainer(for: SetTemplate.self, inMemory: true)
}
