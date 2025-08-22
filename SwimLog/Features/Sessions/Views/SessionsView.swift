import SwiftUI
import SwiftData

@MainActor
struct SessionsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: SessionsViewModel
    @Query private var teams: [Team]
    
    init(modelContext: ModelContext) {
        _viewModel = StateObject(wrappedValue: SessionsViewModel(modelContext: modelContext))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search and Filter Bar
                searchAndFilterBar
                
                // Content
                if viewModel.isLoading {
                    loadingView
                } else if viewModel.filteredSessions.isEmpty {
                    emptyStateView
                } else {
                    sessionsList
                }
            }
            .navigationTitle("Trainingseinheiten")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    sortButton
                    addButton
                }
            }
            .sheet(isPresented: $viewModel.showingNewSession) {
                NewSessionView(modelContext: modelContext) { session in
                    viewModel.loadSessions()
                }
            }
        }
    }
    
    private var searchAndFilterBar: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Sessions durchsuchen...", text: $viewModel.searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                
                if !viewModel.searchText.isEmpty {
                    Button("Löschen") {
                        viewModel.searchText = ""
                    }
                    .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            // Team Filter
            if !teams.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(
                            title: "Alle Teams",
                            isSelected: viewModel.selectedTeam == nil
                        ) {
                            viewModel.selectedTeam = nil
                        }
                        
                        ForEach(teams) { team in
                            FilterChip(
                                title: team.name,
                                isSelected: viewModel.selectedTeam?.id == team.id
                            ) {
                                viewModel.selectedTeam = team
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
    
    private var sessionsList: some View {
        List {
            ForEach(viewModel.filteredSessions) { session in
                NavigationLink {
                    SessionDetailView(session: session, modelContext: modelContext)
                } label: {
                    SessionRowView(session: session)
                }
                .swipeActions(edge: .trailing) {
                    Button("Löschen", role: .destructive) {
                        viewModel.deleteSession(session)
                    }
                    
                    Button("Duplizieren") {
                        viewModel.duplicateSession(session)
                    }
                    .tint(.blue)
                }
            }
        }
        .listStyle(PlainListStyle())
        .refreshable {
            viewModel.loadSessions()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            VStack(spacing: 8) {
                Text("Keine Trainingseinheiten")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Erstellen Sie Ihre erste Trainingseinheit und beginnen Sie mit der Dokumentation")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button {
                viewModel.showingNewSession = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Neue Einheit erstellen")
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
        .background(Color(.systemGroupedBackground))
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            
            Text("Lade Trainingseinheiten...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var sortButton: some View {
        Menu {
            ForEach(SessionSortOrder.allCases, id: \.rawValue) { sortOrder in
                Button {
                    viewModel.sortOrder = sortOrder
                } label: {
                    HStack {
                        Text(sortOrder.rawValue)
                        if viewModel.sortOrder == sortOrder {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
        }
    }
    
    private var addButton: some View {
        Button {
            viewModel.showingNewSession = true
        } label: {
            Image(systemName: "plus")
        }
    }
}

@MainActor
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(16)
        }
    }
}

@MainActor
struct SessionRowView: View {
    let session: Session
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.title)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Text(session.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    if let team = session.team {
                        Text(team.name)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(8)
                    }
                    
                    if let location = session.location {
                        Text(location)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            HStack(spacing: 16) {
                if let duration = session.duration {
                    Label("\(Int(duration / 60)) min", systemImage: "clock")
                }
                
                if let sessionLoad = session.sessionLoad {
                    Label("Load \(Int(sessionLoad))", systemImage: "heart")
                }
                
                if let totalDistance = session.totalDistance, totalDistance > 0 {
                    Label("\(Int(totalDistance))m", systemImage: "ruler")
                }
                
                Spacer()
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
