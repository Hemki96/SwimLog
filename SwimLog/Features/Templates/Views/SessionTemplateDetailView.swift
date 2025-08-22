import SwiftUI
import SwiftData

struct SessionTemplateDetailView: View {
    let template: SessionTemplate
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    @State private var showingCreateSession = false
    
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
                            
                            if let category = template.category {
                                Text(category)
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
                        Label("\(template.estimatedDuration) min", systemImage: "clock")
                        Spacer()
                        Label("\(template.sets.count) Sets", systemImage: "list.bullet")
                    }
                    .foregroundColor(.secondary)
                    
                    if let description = template.templateDescription, !description.isEmpty {
                        Text(description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Sets
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Sets")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Spacer()
                        
                        Button("Session erstellen") {
                            showingCreateSession = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    
                    if template.sets.isEmpty {
                        Text("Noch keine Sets im Template")
                            .foregroundColor(.secondary)
                            .italic()
                    } else {
                        ForEach(template.sets) { set in
                            SetTemplateRow(template: set)
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Statistics
                VStack(alignment: .leading, spacing: 12) {
                    Text("Template-Statistiken")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        StatCard(title: "Gesamtdistanz", value: "\(totalDistance)m")
                        StatCard(title: "Durchschnittszeit", value: String(format: "%.1fs", averageTime))
                        StatCard(title: "Intensität", value: averageIntensity)
                        StatCard(title: "Erstellt", value: template.createdAt.formatted(date: .abbreviated, time: .omitted))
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
            EditSessionTemplateView(template: template)
        }
        .sheet(isPresented: $showingCreateSession) {
            CreateSessionFromTemplateView(template: template)
        }
    }
    
    private var totalDistance: Int {
        template.sets.compactMap { $0.distance }.reduce(0, +)
    }
    
    private var averageTime: Double {
        let times = template.sets.compactMap { $0.targetTime }
        guard !times.isEmpty else { return 0 }
        return times.reduce(0, +) / Double(times.count)
    }
    
    private var averageIntensity: String {
        let intensities = template.sets.map { $0.intensity }
        let moderateCount = intensities.filter { $0 == .moderate }.count
        let hardCount = intensities.filter { $0 == .hard || $0 == .veryHard || $0 == .maximum }.count
        
        if hardCount > moderateCount {
            return "Hoch"
        } else if moderateCount > hardCount {
            return "Moderat"
        } else {
            return "Einfach"
        }
    }
}



#Preview {
    NavigationView {
        SessionTemplateDetailView(template: SessionTemplate(name: "Warm-up Session"))
    }
    .modelContainer(for: SessionTemplate.self, inMemory: true)
}
