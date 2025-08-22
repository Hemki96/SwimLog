//
//  DashboardView.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var analyticsService: AnalyticsService
    @StateObject private var exportService: ExportService
    
    @State private var filters = DashboardFilters()
    @State private var summary = DashboardSummary.empty
    @State private var weeklyVolumeData: [WeeklyVolumeData] = []
    @State private var zoneDistributionData: [ZoneDistributionData] = []
    @State private var rpeTrendData: [RPETrendData] = []
    @State private var attendanceData: [AttendanceData] = []
    @State private var pbRateData: [PBRateData] = []
    
    @State private var isLoading = false
    @State private var showingExportSheet = false
    @State private var exportData: Data?
    @StateObject private var seedService: SeedService
    
    init(modelContext: ModelContext) {
        let analytics = AnalyticsService(modelContext: modelContext)
        let export = ExportService(analyticsService: analytics)
        let seed = SeedService(modelContext: modelContext)
        _analyticsService = StateObject(wrappedValue: analytics)
        _exportService = StateObject(wrappedValue: export)
        _seedService = StateObject(wrappedValue: seed)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Filters Section
                    DashboardFiltersView(filters: $filters)
                    
                    // Summary Cards
                    DashboardSummaryView(summary: summary)
                    
                    // Charts
                    Group {
                        WeeklyVolumeChart(data: weeklyVolumeData)
                        ZoneDistributionChart(data: zoneDistributionData)
                        RPETrendChart(data: rpeTrendData)
                        AttendanceChart(data: attendanceData)
                        PBRateChart(data: pbRateData)
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Export") {
                        showingExportSheet = true
                    }
                }
            }
            .refreshable {
                await loadDashboardData()
            }
            .task {
                await seedService.seedDemoData()
                await loadDashboardData()
            }
            .sheet(isPresented: $showingExportSheet) {
                ExportSheetView(exportService: exportService, filters: filters)
            }
        }
    }
    
    private func loadDashboardData() async {
        isLoading = true
        
        async let summaryTask = analyticsService.getDashboardSummary(filters: filters)
        async let weeklyVolumeTask = analyticsService.getWeeklyVolumeData(filters: filters)
        async let zoneDistributionTask = analyticsService.getZoneDistributionData(filters: filters)
        async let rpeTrendTask = analyticsService.getRPETrendData(filters: filters)
        async let attendanceTask = analyticsService.getAttendanceData(filters: filters)
        async let pbRateTask = analyticsService.getPBRateData(filters: filters)
        
        let (summaryResult, weeklyVolumeResult, zoneDistributionResult, rpeTrendResult, attendanceResult, pbRateResult) = await (
            summaryTask,
            weeklyVolumeTask,
            zoneDistributionTask,
            rpeTrendTask,
            attendanceTask,
            pbRateTask
        )
        
        await MainActor.run {
            summary = summaryResult
            weeklyVolumeData = weeklyVolumeResult
            zoneDistributionData = zoneDistributionResult
            rpeTrendData = rpeTrendResult
            attendanceData = attendanceResult
            pbRateData = pbRateResult
            isLoading = false
        }
    }
}



// MARK: - Dashboard Summary View

struct DashboardSummaryView: View {
    let summary: DashboardSummary
    
    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            SummaryCard(
                title: "Sessions",
                value: "\(summary.totalSessions)",
                icon: "calendar"
            )
            
            SummaryCard(
                title: "Distance",
                value: "\(Int(summary.totalDistance))m",
                icon: "figure.swimming"
            )
            
            SummaryCard(
                title: "Attendance",
                value: "\(Int(summary.averageAttendance * 100))%",
                icon: "person.2"
            )
            
            SummaryCard(
                title: "Load",
                value: String(format: "%.1f", summary.totalLoad),
                icon: "chart.bar"
            )
            
            SummaryCard(
                title: "Avg RPE",
                value: summary.averageRPE.map { String(format: "%.1f", $0) } ?? "N/A",
                icon: "heart"
            )
            
            SummaryCard(
                title: "PBs",
                value: "\(summary.pbCount)",
                icon: "trophy"
            )
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

// MARK: - Export Sheet View

struct ExportSheetView: View {
    @ObservedObject var exportService: ExportService
    let filters: DashboardFilters
    @Environment(\.dismiss) private var dismiss
    @State private var isGeneratingPDF = false
    
    var body: some View {
        NavigationView {
            List {
                Section("Export Options") {
                    Button("Export Sessions to CSV") {
                        // TODO: Implement CSV export
                    }
                    
                    Button("Export Sets to CSV") {
                        // TODO: Implement CSV export
                    }
                    
                    Button("Export Attendance to CSV") {
                        // TODO: Implement CSV export
                    }
                    
                    Button("Generate Dashboard PDF") {
                        Task {
                            isGeneratingPDF = true
                            let pdfData = await exportService.generateDashboardPDF(filters: filters)
                            isGeneratingPDF = false
                            
                            if let data = pdfData {
                                // TODO: Share PDF
                            }
                        }
                    }
                    .disabled(isGeneratingPDF)
                }
            }
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    DashboardView(modelContext: try! ModelContainer(for: Athlete.self, Team.self, Session.self, TrainingSet.self, Attendance.self, Split.self, Note.self).mainContext)
}
