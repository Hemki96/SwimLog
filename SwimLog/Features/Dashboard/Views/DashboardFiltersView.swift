import SwiftUI
import SwiftData

struct DashboardFiltersView: View {
    @Binding var filters: DashboardFilters
    @Query private var athletes: [Athlete]
    @Query private var teams: [Team]
    
    @State private var showingDatePicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Filter")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                // Athlete Filter
                VStack(alignment: .leading, spacing: 8) {
                    Text("Athlet")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Picker("Athlet", selection: $filters.selectedAthlete) {
                        Text("Alle Athleten").tag(nil as Athlete?)
                        ForEach(athletes) { athlete in
                            Text(athlete.name).tag(athlete as Athlete?)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                // Team Filter
                VStack(alignment: .leading, spacing: 8) {
                    Text("Team")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Picker("Team", selection: $filters.selectedTeam) {
                        Text("Alle Teams").tag(nil as Team?)
                        ForEach(teams) { team in
                            Text(team.name).tag(team as Team?)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                // Date Range Filter
                VStack(alignment: .leading, spacing: 8) {
                    Text("Zeitraum")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    HStack {
                        Button(action: { showingDatePicker = true }) {
                            HStack {
                                Image(systemName: "calendar")
                                Text(dateRangeText)
                                Spacer()
                                Image(systemName: "chevron.down")
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        }
                        
                        Button("Heute") {
                            filters.dateRange = .today
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
                
                // Quick Date Range Buttons
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(DateRange.allCases, id: \.self) { range in
                            Button(range.displayName) {
                                filters.dateRange = range
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            .background(filters.dateRange == range ? Color.blue : Color.clear)
                            .foregroundColor(filters.dateRange == range ? .white : .primary)
                            .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Include Private Notes Toggle
                Toggle("Private Notizen einschließen", isOn: $filters.includePrivateData)
                    .font(.subheadline)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .sheet(isPresented: $showingDatePicker) {
            CustomDateRangeView(filters: $filters)
        }
    }
    
    private var dateRangeText: String {
        switch filters.dateRange {
        case .today:
            return "Heute"
        case .yesterday:
            return "Gestern"
        case .lastWeek:
            return "Letzte Woche"
        case .lastMonth:
            return "Letzter Monat"
        case .last3Months:
            return "Letzte 3 Monate"
        case .last6Months:
            return "Letzte 6 Monate"
        case .lastYear:
            return "Letztes Jahr"
        case .custom(let start, let end):
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
        }
    }
}

struct CustomDateRangeView: View {
    @Binding var filters: DashboardFilters
    @Environment(\.dismiss) private var dismiss
    
    @State private var startDate = Date()
    @State private var endDate = Date()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Startdatum")
                        .font(.headline)
                    
                    DatePicker("Startdatum", selection: $startDate, displayedComponents: .date)
                        .datePickerStyle(.compact)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Enddatum")
                        .font(.headline)
                    
                    DatePicker("Enddatum", selection: $endDate, displayedComponents: .date)
                        .datePickerStyle(.compact)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Benutzerdefinierter Zeitraum")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Anwenden") {
                        filters.dateRange = .custom(start: startDate, end: endDate)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    DashboardFiltersView(filters: .constant(DashboardFilters()))
        .modelContainer(for: Athlete.self, inMemory: true)
}
