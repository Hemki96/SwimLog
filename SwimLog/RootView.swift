import SwiftUI
import SwiftData

@MainActor
struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab: AppTab = .sessions
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(AppTab.allCases, id: \.rawValue) { tab in
                tabView(for: tab)
                    .tabItem {
                        Image(systemName: tab.systemImage)
                        Text(tab.rawValue)
                    }
                    .tag(tab)
            }
        }
        .tint(.blue)
        .onAppear {
            print("RootView appeared successfully")
        }
    }
    
    @ViewBuilder
    private func tabView(for tab: AppTab) -> some View {
        switch tab {
        case .sessions:
            NavigationStack {
                VStack(spacing: 24) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    VStack(spacing: 8) {
                        Text("Trainingseinheiten")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Verwalten Sie Ihre Trainingseinheiten")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                }
                .navigationTitle("Sessions")
            }
        case .athletes:
            AthletesView()
        case .teams:
            TeamsView()
        case .analytics:
            NavigationStack {
                VStack(spacing: 24) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 60))
                        .foregroundColor(.purple)
                    
                    VStack(spacing: 8) {
                        Text("Dashboard")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Analysieren Sie Ihre Leistungsdaten")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                }
                .navigationTitle("Dashboard")
            }
        case .templates:
            TemplatesView()
        case .settings:
            SettingsView(modelContext: modelContext)
        }
    }
}



@MainActor
struct SettingsView: View {
    let modelContext: ModelContext
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "gear.badge.checkmark")
                    .font(.system(size: 60))
                    .foregroundColor(.red)
                
                VStack(spacing: 8) {
                    Text("Einstellungen")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Konfigurieren Sie die App nach Ihren Wünschen")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                
                VStack(spacing: 12) {
                    SettingsCard(
                        title: "Datenschutz",
                        subtitle: "Daten exportieren und verwalten",
                        icon: "shield.checkered"
                    )
                    
                    SettingsCard(
                        title: "Backup & Sync",
                        subtitle: "Daten sichern und synchronisieren",
                        icon: "icloud.and.arrow.up"
                    )
                    
                    SettingsCard(
                        title: "App Info",
                        subtitle: "Version und rechtliche Hinweise",
                        icon: "info.circle"
                    )
                }
            }
            .navigationTitle("Einstellungen")
        }
    }
}

struct SettingsCard: View {
    let title: String
    let subtitle: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.red)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}
