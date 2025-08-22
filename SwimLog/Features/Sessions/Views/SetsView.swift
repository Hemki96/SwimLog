import SwiftUI
import SwiftData

struct SetsView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var session: Session
    let modelContext: ModelContext
    
    var body: some View {
        NavigationStack {
            VStack {
                if session.sets.isEmpty {
                    emptyStateView
                } else {
                    setsList
                }
            }
            .navigationTitle("Trainingssets")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fertig") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Button("Hinzufügen") {
                        addSet()
                    }
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "list.bullet.clipboard")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            VStack(spacing: 8) {
                Text("Keine Trainingssets")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Fügen Sie Trainingssets zu dieser Session hinzu")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button {
                addSet()
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Erstes Set hinzufügen")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.blue)
                .cornerRadius(12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var setsList: some View {
        List {
            ForEach(session.sets.sorted(by: { $0.order < $1.order })) { set in
                TrainingSetRowView(set: set)
            }
            .onDelete(perform: deleteSets)
        }
    }
    
    private func addSet() {
        // This would open a set creation view
        // For now, we'll create a basic set
        let newOrder = (session.sets.map { $0.order }.max() ?? 0) + 1
        // Note: This is a placeholder - you'd need to implement TrainingSet creation
        print("Would add new set with order \(newOrder)")
    }
    
    private func deleteSets(offsets: IndexSet) {
        let sortedSets = session.sets.sorted(by: { $0.order < $1.order })
        for index in offsets {
            let set = sortedSets[index]
            modelContext.delete(set)
        }
        
        do {
            try modelContext.save()
        } catch {
            print("Error deleting sets: \(error)")
        }
    }
}

struct TrainingSetRowView: View {
    let set: TrainingSet
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Set \(set.order)")
                    .font(.headline)
                    .foregroundColor(.blue)
                
                Spacer()
                
                Text(set.zone.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.orange.opacity(0.2))
                    .foregroundColor(.orange)
                    .cornerRadius(4)
            }
            
            if let notes = set.notes, !notes.isEmpty {
                Text(notes)
                    .font(.body)
                    .foregroundColor(.primary)
            }
            
            HStack(spacing: 16) {
                if set.distance > 0 {
                    Label("\(Int(set.distance))m", systemImage: "ruler")
                }
                
                if set.reps > 0 {
                    Label("\(set.reps) Wdh.", systemImage: "repeat")
                }
                
                if set.rest > 0 {
                    Label("\(Int(set.rest))s Pause", systemImage: "pause.circle")
                }
                
                Spacer()
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
