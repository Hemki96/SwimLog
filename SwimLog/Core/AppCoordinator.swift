import SwiftUI
import SwiftData

@MainActor
final class AppCoordinator: ObservableObject {
    @Published var selectedTab: AppTab = .sessions
    @Published var isLoading = false
    @Published var showError = false
    @Published var errorMessage = ""
    
    var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func selectTab(_ tab: AppTab) {
        selectedTab = tab
    }
    
    func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }
    
    func dismissError() {
        showError = false
        errorMessage = ""
    }
}

enum AppTab: String, CaseIterable {
    case sessions = "Sessions"
    case athletes = "Athleten"
    case teams = "Teams"
    case analytics = "Dashboard"
    case templates = "Templates"
    case settings = "Einstellungen"
    
    var systemImage: String {
        switch self {
        case .sessions: return "calendar"
        case .athletes: return "person.2"
        case .teams: return "person.3"
        case .analytics: return "chart.bar"
        case .templates: return "doc.on.doc"
        case .settings: return "gear"
        }
    }
    
    var color: Color {
        switch self {
        case .sessions: return .blue
        case .athletes: return .green
        case .teams: return .orange
        case .analytics: return .purple
        case .templates: return .indigo
        case .settings: return .red
        }
    }
}
