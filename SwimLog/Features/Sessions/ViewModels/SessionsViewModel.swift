import SwiftUI
import SwiftData

@MainActor
final class SessionsViewModel: ObservableObject {
    @Published var sessions: [Session] = []
    @Published var isLoading = false
    @Published var showingNewSession = false
    @Published var searchText = ""
    @Published var selectedTeam: Team?
    @Published var sortOrder: SessionSortOrder = .dateDescending
    
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadSessions()
    }
    
    var filteredSessions: [Session] {
        var filtered = sessions
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { session in
                session.title.localizedCaseInsensitiveContains(searchText) ||
                session.notes?.localizedCaseInsensitiveContains(searchText) == true ||
                session.team?.name.localizedCaseInsensitiveContains(searchText) == true
            }
        }
        
        // Filter by team
        if let selectedTeam = selectedTeam {
            filtered = filtered.filter { $0.team?.id == selectedTeam.id }
        }
        
        // Sort
        return filtered.sorted(by: { lhs, rhs in
            switch sortOrder {
            case .dateAscending:
                return lhs.date < rhs.date
            case .dateDescending:
                return lhs.date > rhs.date
            case .titleAscending:
                return lhs.title < rhs.title
            case .titleDescending:
                return lhs.title > rhs.title
            case .durationAscending:
                return (lhs.duration ?? 0) < (rhs.duration ?? 0)
            case .durationDescending:
                return (lhs.duration ?? 0) > (rhs.duration ?? 0)
            }
        })
    }
    
    func loadSessions() {
        isLoading = true
        
        Task {
            do {
                let descriptor = FetchDescriptor<Session>(
                    sortBy: [SortDescriptor(\.date, order: .reverse)]
                )
                sessions = try modelContext.fetch(descriptor)
            } catch {
                logError("Error loading sessions", error: error)
                ErrorPresenter.shared.presentDataFetchError(error, context: "Sessions")
            }
            
            isLoading = false
        }
    }
    
    func createSession(title: String = "Neue Trainingseinheit", team: Team? = nil) {
        let session = Session(
            date: Date(),
            title: title,
            duration: 90 * 60, // 90 minutes in seconds
            team: team
        )
        
        modelContext.insert(session)
        
        do {
            try modelContext.save()
            loadSessions()
        } catch {
            logError("Error creating session", error: error)
            ErrorPresenter.shared.presentSaveError(error, context: "Session Creation")
        }
    }
    
    func deleteSession(_ session: Session) {
        modelContext.delete(session)
        
        do {
            try modelContext.save()
            loadSessions()
        } catch {
            logError("Error deleting session", error: error)
            ErrorPresenter.shared.presentSaveError(error, context: "Session Deletion")
        }
    }
    
    func duplicateSession(_ session: Session) {
        let newSession = Session(
            date: Date(),
            title: session.title + " (Kopie)",
            duration: session.duration,
            totalDistance: session.totalDistance,
            sessionLoad: session.sessionLoad,
            notes: session.notes,
            team: session.team
        )
        
        modelContext.insert(newSession)
        
        do {
            try modelContext.save()
            loadSessions()
        } catch {
            logError("Error duplicating session", error: error)
            ErrorPresenter.shared.presentSaveError(error, context: "Session Duplication")
        }
    }
}

enum SessionSortOrder: String, CaseIterable {
    case dateDescending = "Datum (neueste zuerst)"
    case dateAscending = "Datum (älteste zuerst)"
    case titleAscending = "Titel (A-Z)"
    case titleDescending = "Titel (Z-A)"
    case durationAscending = "Dauer (kürzeste zuerst)"
    case durationDescending = "Dauer (längste zuerst)"
}
