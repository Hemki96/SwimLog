import SwiftUI
import SwiftData

struct SessionDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var session: Session
    let modelContext: ModelContext
    
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    @State private var showingSetsView = false
    @State private var showingAttendanceView = false
    @State private var showingExportSheet = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerCard
                metricsCards
                setsSection
                attendanceSection
                notesSection
            }
            .padding()
        }
        .navigationTitle("Trainingseinheit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                shareButton
                editButton
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditSessionView(session: session, modelContext: modelContext)
        }
        .sheet(isPresented: $showingSetsView) {
            SetsView(session: session, modelContext: modelContext)
        }
        .sheet(isPresented: $showingAttendanceView) {
            AttendanceView(session: session, modelContext: modelContext)
        }
        .alert("Trainingseinheit löschen", isPresented: $showingDeleteAlert) {
            Button("Löschen", role: .destructive) {
                deleteSession()
            }
            Button("Abbrechen", role: .cancel) { }
        } message: {
            Text("Diese Aktion kann nicht rückgängig gemacht werden.")
        }
    }
    
    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(session.title)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(session.date.formatted(date: .complete, time: .shortened))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if let team = session.team {
                    VStack(alignment: .trailing) {
                        Text("Team")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Text(team.name)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(8)
                    }
                }
            }
            
            Divider()
            
            HStack(spacing: 20) {
                if let duration = session.duration {
                    InfoItem(
                        icon: "clock",
                        title: "Dauer",
                        value: "\(Int(duration / 60)) min"
                    )
                }
                
                if let location = session.location {
                    InfoItem(
                        icon: "location",
                        title: "Ort",
                        value: location
                    )
                }
                
                if let sessionLoad = session.sessionLoad {
                    InfoItem(
                        icon: "heart.fill",
                        title: "Load",
                        value: "\(Int(sessionLoad))"
                    )
                }
                
                if let totalDistance = session.totalDistance, totalDistance > 0 {
                    InfoItem(
                        icon: "ruler",
                        title: "Distanz",
                        value: "\(Int(totalDistance))m"
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var metricsCards: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            MetricCard(
                title: "Session Load",
                value: "\(Int(session.sessionLoad ?? 0))",
                subtitle: "Trainingsbelastung",
                color: .orange,
                icon: "bolt.fill"
            )
            
            MetricCard(
                title: "Sets",
                value: "\(session.sets.count)",
                subtitle: "Übungen",
                color: .green,
                icon: "list.bullet"
            )
        }
    }
    
    private var setsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Trainingssets")
                    .font(.headline)
                
                Spacer()
                
                Button("Verwalten") {
                    showingSetsView = true
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if session.sets.isEmpty {
                EmptyStateCard(
                    icon: "list.bullet",
                    title: "Keine Sets",
                    subtitle: "Fügen Sie Trainingssets hinzu"
                ) {
                    showingSetsView = true
                }
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(session.sets.sorted(by: { $0.order < $1.order }).prefix(3)) { set in
                        SetRowView(set: set)
                    }
                    
                    if session.sets.count > 3 {
                        Button("Alle \(session.sets.count) Sets anzeigen") {
                            showingSetsView = true
                        }
                        .font(.subheadline)
                        .foregroundColor(.blue)
                        .padding(.top, 4)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var attendanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Anwesenheit")
                    .font(.headline)
                
                Spacer()
                
                Button("Verwalten") {
                    showingAttendanceView = true
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if session.attendances.isEmpty {
                EmptyStateCard(
                    icon: "person.2",
                    title: "Keine Anwesenheit",
                    subtitle: "Anwesenheit verwalten"
                ) {
                    showingAttendanceView = true
                }
            } else {
                AttendanceSummaryView(attendance: session.attendances)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notizen")
                .font(.headline)
            
            if let notes = session.notes, !notes.isEmpty {
                Text(notes)
                    .font(.body)
                    .foregroundColor(.secondary)
            } else {
                Text("Keine Notizen vorhanden")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .italic()
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var shareButton: some View {
        Button {
            showingExportSheet = true
        } label: {
            Image(systemName: "square.and.arrow.up")
        }
    }
    
    private var editButton: some View {
        Button {
            showingEditSheet = true
        } label: {
            Image(systemName: "pencil")
        }
    }
    
    private func deleteSession() {
        modelContext.delete(session)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Error deleting session: \(error)")
        }
    }
}

struct InfoItem: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct EmptyStateCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.secondary)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SetRowView: View {
    let set: TrainingSet
    
    var body: some View {
        HStack {
            Text("#\(set.order)")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
                .frame(width: 30, alignment: .leading)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("\(set.reps)×\(set.distance)m \(set.stroke.rawValue)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 8) {
                    Text(set.zone.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                    
                    if set.rest > 0 {
                        Text("Pause: \(Int(set.rest))s")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(Color(.systemGray6))
        .cornerRadius(6)
    }
}

struct AttendanceSummaryView: View {
    let attendance: [Attendance]
    
    var body: some View {
        HStack(spacing: 16) {
            AttendanceStatusView(
                title: "Anwesend",
                count: attendance.filter { $0.isPresent }.count,
                color: .green
            )
            
            AttendanceStatusView(
                title: "Abwesend",
                count: attendance.filter { !$0.isPresent }.count,
                color: .red
            )
        }
    }
}

struct AttendanceStatusView: View {
    let title: String
    let count: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}
