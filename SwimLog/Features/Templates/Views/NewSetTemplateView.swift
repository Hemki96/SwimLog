import SwiftUI
import SwiftData

struct NewSetTemplateView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var description = ""
    @State private var distance: Int?
    @State private var stroke = ""
    @State private var repetitions = 1
    @State private var restInterval: Int?
    @State private var targetTime: TimeInterval?
    @State private var intensity = TrainingIntensity.moderate
    @State private var showingTimeInput = false
    @State private var timeString = ""
    
    let strokes = ["Freistil", "Rücken", "Brust", "Schmetterling", "Lagen"]
    let distances = [25, 50, 100, 200, 400, 800, 1500]
    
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
            .navigationTitle("Neues Set-Template")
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
        }
    }
    
    private func saveTemplate() {
        let template = SetTemplate(
            name: name,
            setDescription: description.isEmpty ? nil : description,
            distance: distance,
            stroke: stroke.isEmpty ? nil : stroke,
            repetitions: repetitions,
            restInterval: restInterval,
            targetTime: targetTime,
            intensity: intensity
        )
        
        modelContext.insert(template)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error saving set template: \(error)")
        }
    }
}

struct TimeInputView: View {
    @Binding var timeString: String
    @Binding var targetTime: TimeInterval?
    @Environment(\.dismiss) private var dismiss
    
    @State private var minutes = 0
    @State private var seconds = 0
    @State private var milliseconds = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Zielzeit eingeben")
                    .font(.headline)
                
                HStack(spacing: 20) {
                    VStack {
                        Text("Minuten")
                            .font(.caption)
                        Picker("Minuten", selection: $minutes) {
                            ForEach(0...59, id: \.self) { minute in
                                Text("\(minute)").tag(minute)
                            }
                        }
                        .pickerStyle(.wheel)
                    }
                    
                    VStack {
                        Text("Sekunden")
                            .font(.caption)
                        Picker("Sekunden", selection: $seconds) {
                            ForEach(0...59, id: \.self) { second in
                                Text("\(second)").tag(second)
                            }
                        }
                        .pickerStyle(.wheel)
                    }
                    
                    VStack {
                        Text("Hundertstel")
                            .font(.caption)
                        Picker("Hundertstel", selection: $milliseconds) {
                            ForEach(0...99, id: \.self) { ms in
                                Text("\(ms)").tag(ms)
                            }
                        }
                        .pickerStyle(.wheel)
                    }
                }
                
                Text("\(minutes):\(String(format: "%02d", seconds)).\(String(format: "%02d", milliseconds))")
                    .font(.title)
                    .fontWeight(.bold)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Zeit eingeben")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("OK") {
                        let totalSeconds = Double(minutes * 60 + seconds) + Double(milliseconds) / 100.0
                        targetTime = totalSeconds
                        timeString = "\(minutes):\(String(format: "%02d", seconds)).\(String(format: "%02d", milliseconds))"
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NewSetTemplateView()
        .modelContainer(for: SetTemplate.self, inMemory: true)
}
