import SwiftUI
import SwiftData

struct SetTemplateDetailView: View {
    let template: SetTemplate
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(template.name)
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            Text(template.intensity.rawValue)
                                .font(.title3)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button(action: { showingEditSheet = true }) {
                            Image(systemName: "pencil")
                                .font(.title2)
                        }
                    }
                    
                    HStack {
                        if let distance = template.distance {
                            Label("\(distance)m", systemImage: "figure.pool.swim")
                        }
                        
                        Spacer()
                        
                        Label("\(template.repetitions)x", systemImage: "repeat")
                    }
                    .foregroundColor(.secondary)
                    
                    if let description = template.setDescription, !description.isEmpty {
                        Text(description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Details
                VStack(alignment: .leading, spacing: 12) {
                    Text("Set-Details")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    VStack(spacing: 16) {
                        DetailRow(title: "Distanz", value: template.distance.map { "\($0)m" } ?? "Keine Angabe")
                        DetailRow(title: "Schwimmart", value: template.stroke ?? "Keine Angabe")
                        DetailRow(title: "Wiederholungen", value: "\(template.repetitions)x")
                        DetailRow(title: "Pause", value: template.restInterval.map { "\($0)s" } ?? "Keine Angabe")
                        DetailRow(title: "Zielzeit", value: template.targetTime.map { formatTime($0) } ?? "Keine Angabe")
                        DetailRow(title: "Intensität", value: template.intensity.rawValue)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Usage Statistics
                VStack(alignment: .leading, spacing: 12) {
                    Text("Verwendung")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        StatCard(title: "Erstellt", value: template.createdAt.formatted(date: .abbreviated, time: .omitted))
                        StatCard(title: "Aktualisiert", value: template.updatedAt.formatted(date: .abbreviated, time: .omitted))
                        StatCard(title: "Favorit", value: template.isFavorite ? "Ja" : "Nein")
                        StatCard(title: "ID", value: template.id.uuidString.prefix(8).description)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            .padding()
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingEditSheet) {
            EditSetTemplateView(template: template)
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

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationView {
        SetTemplateDetailView(template: SetTemplate(name: "Warm-up Set", distance: 100, stroke: "Freistil"))
    }
    .modelContainer(for: SetTemplate.self, inMemory: true)
}
