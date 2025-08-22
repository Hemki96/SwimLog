import SwiftUI
import SwiftData

struct AttendanceView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var session: Session
    let modelContext: ModelContext
    
    @Query private var athletes: [Athlete]
    
    var body: some View {
        NavigationStack {
            VStack {
                if athletes.isEmpty {
                    emptyStateView
                } else {
                    attendanceList
                }
            }
            .navigationTitle("Anwesenheit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fertig") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "person.2.badge.checkmark")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            VStack(spacing: 8) {
                Text("Keine Athleten")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Erstellen Sie zuerst Athleten, um die Anwesenheit zu verwalten")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var attendanceList: some View {
        List {
            ForEach(athletes) { athlete in
                AttendanceRowView(
                    athlete: athlete,
                    attendance: attendanceForAthlete(athlete),
                    onTogglePresence: {
                        toggleAttendance(for: athlete)
                    }
                )
            }
        }
    }
    
    private func attendanceForAthlete(_ athlete: Athlete) -> Attendance? {
        session.attendances.first { $0.athlete?.id == athlete.id }
    }
    
    private func toggleAttendance(for athlete: Athlete) {
        if let existingAttendance = attendanceForAthlete(athlete) {
            existingAttendance.isPresent.toggle()
        } else {
            let newAttendance = Attendance(isPresent: true, athlete: athlete, session: session)
            modelContext.insert(newAttendance)
        }
        
        do {
            try modelContext.save()
        } catch {
            print("Error updating attendance: \(error)")
        }
    }
}

struct AttendanceRowView: View {
    let athlete: Athlete
    let attendance: Attendance?
    let onTogglePresence: () -> Void
    
    private var isPresent: Bool {
        attendance?.isPresent ?? false
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(athlete.name)
                    .font(.headline)
                
                Text("Alter: \(athlete.age)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onTogglePresence) {
                HStack {
                    Image(systemName: isPresent ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(isPresent ? .green : .gray)
                    
                    Text(isPresent ? "Anwesend" : "Abwesend")
                        .foregroundColor(isPresent ? .green : .gray)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isPresent ? Color.green.opacity(0.1) : Color.gray.opacity(0.1))
                .cornerRadius(8)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}
