//
//  ExportService.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import PDFKit
import SwiftUI

@MainActor
class ExportService: ObservableObject {
    private let analyticsService: AnalyticsService
    
    init(analyticsService: AnalyticsService) {
        self.analyticsService = analyticsService
    }
    
    // MARK: - CSV Export
    
    func exportSessionsToCSV(sessions: [Session]) -> String {
        let headers = [
            "Date",
            "Title",
            "Athlete",
            "Team",
            "Total Distance (m)",
            "Duration (min)",
            "Average RPE",
            "Session Load",
            "Attendance Rate (%)",
            "Location",
            "Notes"
        ]
        
        var csv = headers.joined(separator: ",") + "\n"
        
        for session in sessions {
            let row = [
                formatDate(session.date),
                escapeCSV(session.title),
                escapeCSV(session.athlete?.name ?? ""),
                escapeCSV(session.team?.name ?? ""),
                String(format: "%.0f", session.calculatedTotalDistance),
                String(format: "%.1f", session.calculatedDuration / 60),
                session.averageRPE.map { String(format: "%.1f", $0) } ?? "",
                String(format: "%.1f", session.sets.reduce(0) { $0 + $1.load }),
                String(format: "%.1f", session.attendanceRate * 100),
                escapeCSV(session.location ?? ""),
                escapeCSV(session.notes ?? "")
            ]
            csv += row.joined(separator: ",") + "\n"
        }
        
        return csv
    }
    
    func exportSetsToCSV(sets: [TrainingSet]) -> String {
        let headers = [
            "Session Date",
            "Session Title",
            "Set Order",
            "Reps",
            "Distance (m)",
            "Stroke",
            "Zone",
            "Rest (s)",
            "Equipment",
            "Target Pace (s/100m)",
            "Actual Time (s)",
            "Actual Pace (s/100m)",
            "RPE",
            "Load",
            "Notes"
        ]
        
        var csv = headers.joined(separator: ",") + "\n"
        
        for set in sets {
            let row = [
                formatDate(set.session?.date ?? Date()),
                escapeCSV(set.session?.title ?? ""),
                String(set.order),
                String(set.reps),
                String(format: "%.0f", set.distance),
                set.stroke.displayName,
                set.zone.displayName,
                String(format: "%.0f", set.rest),
                set.equipment.map { $0.displayName }.joined(separator: ";"),
                set.targetPace.map { String(format: "%.1f", $0) } ?? "",
                set.actualTime.map { String(format: "%.1f", $0) } ?? "",
                set.pacePer100m.map { String(format: "%.1f", $0) } ?? "",
                set.rpe.map { String(format: "%.1f", $0) } ?? "",
                String(format: "%.1f", set.load),
                escapeCSV(set.notes ?? "")
            ]
            csv += row.joined(separator: ",") + "\n"
        }
        
        return csv
    }
    
    func exportAttendanceToCSV(attendances: [Attendance]) -> String {
        let headers = [
            "Session Date",
            "Session Title",
            "Athlete",
            "Present",
            "Arrival Time",
            "Departure Time",
            "Duration (min)",
            "Late",
            "Early Departure",
            "Notes"
        ]
        
        var csv = headers.joined(separator: ",") + "\n"
        
        for attendance in attendances {
            let row = [
                formatDate(attendance.session?.date ?? Date()),
                escapeCSV(attendance.session?.title ?? ""),
                escapeCSV(attendance.athlete?.name ?? ""),
                attendance.isPresent ? "Yes" : "No",
                attendance.arrivalTime.map { formatDateTime($0) } ?? "",
                attendance.departureTime.map { formatDateTime($0) } ?? "",
                attendance.duration.map { String(format: "%.1f", $0 / 60) } ?? "",
                attendance.isLate ? "Yes" : "No",
                attendance.isEarlyDeparture ? "Yes" : "No",
                escapeCSV(attendance.notes ?? "")
            ]
            csv += row.joined(separator: ",") + "\n"
        }
        
        return csv
    }
    
    // MARK: - PDF Export
    
    func generateDashboardPDF(filters: DashboardFilters) async -> Data? {
        let summary = await analyticsService.getDashboardSummary(filters: filters)
        let weeklyVolume = await analyticsService.getWeeklyVolumeData(filters: filters)
        let zoneDistribution = await analyticsService.getZoneDistributionData(filters: filters)
        let rpeTrend = await analyticsService.getRPETrendData(filters: filters)
        let attendance = await analyticsService.getAttendanceData(filters: filters)
        
        let pdfMetaData = [
            kCGPDFContextCreator: "SwimLog Pro",
            kCGPDFContextAuthor: "SwimLog Pro",
            kCGPDFContextTitle: "Training Dashboard Report"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8) // A4
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            let titleFont = UIFont.boldSystemFont(ofSize: 24)
            let subtitleFont = UIFont.systemFont(ofSize: 16)
            let bodyFont = UIFont.systemFont(ofSize: 12)
            
            var yPosition: CGFloat = 50
            
            // Title
            let title = "Training Dashboard Report"
            let titleAttributes = [NSAttributedString.Key.font: titleFont]
            let titleSize = title.size(withAttributes: titleAttributes)
            title.draw(at: CGPoint(x: (pageRect.width - titleSize.width) / 2, y: yPosition), withAttributes: titleAttributes)
            yPosition += titleSize.height + 20
            
            // Date range
            let dateRangeText = "Period: \(filters.dateRange.displayName)"
            let dateAttributes = [NSAttributedString.Key.font: subtitleFont]
            dateRangeText.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: dateAttributes)
            yPosition += 30
            
            // Summary section
            yPosition = drawSummarySection(summary: summary, yPosition: yPosition, pageRect: pageRect, bodyFont: bodyFont)
            yPosition += 30
            
            // Check if we need a new page
            if yPosition > pageRect.height - 200 {
                context.beginPage()
                yPosition = 50
            }
            
            // Weekly volume section
            yPosition = drawWeeklyVolumeSection(weeklyVolume: weeklyVolume, yPosition: yPosition, pageRect: pageRect, bodyFont: bodyFont)
            yPosition += 30
            
            // Check if we need a new page
            if yPosition > pageRect.height - 200 {
                context.beginPage()
                yPosition = 50
            }
            
            // Zone distribution section
            yPosition = drawZoneDistributionSection(zoneDistribution: zoneDistribution, yPosition: yPosition, pageRect: pageRect, bodyFont: bodyFont)
        }
        
        return data
    }
    
    // MARK: - Helper Methods
    
    private func escapeCSV(_ string: String) -> String {
        if string.contains(",") || string.contains("\"") || string.contains("\n") {
            return "\"\(string.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return string
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatDateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    // MARK: - PDF Drawing Methods
    
    private func drawSummarySection(summary: DashboardSummary, yPosition: CGFloat, pageRect: CGRect, bodyFont: UIFont) -> CGFloat {
        var y = yPosition
        
        let title = "Summary"
        let titleAttributes = [NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: 16)]
        title.draw(at: CGPoint(x: 50, y: y), withAttributes: titleAttributes)
        y += 25
        
        let summaryTexts = [
            "Total Sessions: \(summary.totalSessions)",
            "Total Distance: \(String(format: "%.0f", summary.totalDistance))m",
            "Average Attendance: \(String(format: "%.1f", summary.averageAttendance * 100))%",
            "Average RPE: \(summary.averageRPE.map { String(format: "%.1f", $0) } ?? "N/A")",
            "Total Load: \(String(format: "%.1f", summary.totalLoad))",
            "Personal Bests: \(summary.pbCount)",
            "Most Active Zone: \(summary.mostActiveZone?.displayName ?? "N/A")",
            "Most Used Stroke: \(summary.mostUsedStroke?.displayName ?? "N/A")"
        ]
        
        for text in summaryTexts {
            let attributes = [NSAttributedString.Key.font: bodyFont]
            text.draw(at: CGPoint(x: 70, y: y), withAttributes: attributes)
            y += 18
        }
        
        return y
    }
    
    private func drawWeeklyVolumeSection(weeklyVolume: [WeeklyVolumeData], yPosition: CGFloat, pageRect: CGRect, bodyFont: UIFont) -> CGFloat {
        var y = yPosition
        
        let title = "Weekly Volume"
        let titleAttributes = [NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: 16)]
        title.draw(at: CGPoint(x: 50, y: y), withAttributes: titleAttributes)
        y += 25
        
        let headers = ["Week", "Distance (m)", "Sessions", "Avg RPE", "Load"]
        let headerAttributes = [NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: 12)]
        
        for (index, header) in headers.enumerated() {
            let x = 70 + CGFloat(index * 100)
            header.draw(at: CGPoint(x: x, y: y), withAttributes: headerAttributes)
        }
        y += 20
        
        for weekData in weeklyVolume.prefix(8) { // Limit to 8 weeks for PDF
            let weekText = formatDate(weekData.week)
            let distanceText = String(format: "%.0f", weekData.totalDistance)
            let sessionsText = String(weekData.totalSessions)
            let rpeText = weekData.averageRPE.map { String(format: "%.1f", $0) } ?? "N/A"
            let loadText = String(format: "%.1f", weekData.totalLoad)
            
            let texts = [weekText, distanceText, sessionsText, rpeText, loadText]
            for (index, text) in texts.enumerated() {
                let x = 70 + CGFloat(index * 100)
                let attributes = [NSAttributedString.Key.font: bodyFont]
                text.draw(at: CGPoint(x: x, y: y), withAttributes: attributes)
            }
            y += 18
        }
        
        return y
    }
    
    private func drawZoneDistributionSection(zoneDistribution: [ZoneDistributionData], yPosition: CGFloat, pageRect: CGRect, bodyFont: UIFont) -> CGFloat {
        var y = yPosition
        
        let title = "Zone Distribution"
        let titleAttributes = [NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: 16)]
        title.draw(at: CGPoint(x: 50, y: y), withAttributes: titleAttributes)
        y += 25
        
        let headers = ["Zone", "Count", "Percentage", "Distance (m)"]
        let headerAttributes = [NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: 12)]
        
        for (index, header) in headers.enumerated() {
            let x = 70 + CGFloat(index * 120)
            header.draw(at: CGPoint(x: x, y: y), withAttributes: headerAttributes)
        }
        y += 20
        
        for zoneData in zoneDistribution {
            let zoneText = zoneData.zone.displayName
            let countText = String(zoneData.count)
            let percentageText = String(format: "%.1f%%", zoneData.percentage)
            let distanceText = String(format: "%.0f", zoneData.distance)
            
            let texts = [zoneText, countText, percentageText, distanceText]
            for (index, text) in texts.enumerated() {
                let x = 70 + CGFloat(index * 120)
                let attributes = [NSAttributedString.Key.font: bodyFont]
                text.draw(at: CGPoint(x: x, y: y), withAttributes: attributes)
            }
            y += 18
        }
        
        return y
    }
}
