//
//  AnalyticsService.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import SwiftData

@MainActor
class AnalyticsService: ObservableObject {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    // MARK: - Weekly Volume Analytics
    
    func getWeeklyVolumeData(filters: DashboardFilters) async -> [WeeklyVolumeData] {
        let sessions = await getFilteredSessions(filters: filters)
        let calendar = Calendar.current
        
        // Group sessions by week
        var weeklyData: [Date: (distance: Double, sessions: Int, rpeSum: Double, loadSum: Double, rpeCount: Int)] = [:]
        
        for session in sessions {
            let weekStart = calendar.dateInterval(of: .weekOfYear, for: session.date)?.start ?? session.date
            let weekKey = calendar.startOfWeek(for: weekStart)
            
            let current = weeklyData[weekKey] ?? (0, 0, 0, 0, 0)
            let sessionDistance = session.calculatedTotalDistance
            let sessionLoad = session.sets.reduce(0) { $0 + $1.load }
            let sessionRPE = session.averageRPE ?? 0
            
            weeklyData[weekKey] = (
                distance: current.distance + sessionDistance,
                sessions: current.sessions + 1,
                rpeSum: current.rpeSum + sessionRPE,
                loadSum: current.loadSum + sessionLoad,
                rpeCount: current.rpeCount + (session.averageRPE != nil ? 1 : 0)
            )
        }
        
        return weeklyData.map { week, data in
            WeeklyVolumeData(
                week: week,
                totalDistance: data.distance,
                totalSessions: data.sessions,
                averageRPE: data.rpeCount > 0 ? data.rpeSum / Double(data.rpeCount) : nil,
                totalLoad: data.loadSum
            )
        }.sorted { $0.week < $1.week }
    }
    
    // MARK: - Zone Distribution Analytics
    
    func getZoneDistributionData(filters: DashboardFilters) async -> [ZoneDistributionData] {
        let sessions = await getFilteredSessions(filters: filters)
        var zoneCounts: [TrainingZone: Int] = [:]
        var zoneDistances: [TrainingZone: Double] = [:]
        var totalSets = 0
        
        for session in sessions {
            for set in session.sets {
                zoneCounts[set.zone, default: 0] += 1
                zoneDistances[set.zone, default: 0] += set.totalDistance
                totalSets += 1
            }
        }
        
        return TrainingZone.allCases.map { zone in
            let count = zoneCounts[zone] ?? 0
            let distance = zoneDistances[zone] ?? 0
            let percentage = totalSets > 0 ? Double(count) / Double(totalSets) * 100 : 0
            
            return ZoneDistributionData(
                zone: zone,
                count: count,
                percentage: percentage,
                distance: distance
            )
        }.filter { $0.count > 0 }
    }
    
    // MARK: - RPE Trend Analytics
    
    func getRPETrendData(filters: DashboardFilters) async -> [RPETrendData] {
        let sessions = await getFilteredSessions(filters: filters)
        let calendar = Calendar.current
        
        // Group sessions by day
        var dailyData: [Date: (rpeSum: Double, sessionCount: Int, loadSum: Double, rpeCount: Int)] = [:]
        
        for session in sessions {
            guard let averageRPE = session.averageRPE else { continue }
            let dayKey = calendar.startOfDay(for: session.date)
            let sessionLoad = session.sets.reduce(0) { $0 + $1.load }
            
            let current = dailyData[dayKey] ?? (0, 0, 0, 0)
            dailyData[dayKey] = (
                rpeSum: current.rpeSum + averageRPE,
                sessionCount: current.sessionCount + 1,
                loadSum: current.loadSum + sessionLoad,
                rpeCount: current.rpeCount + 1
            )
        }
        
        return dailyData.map { date, data in
            RPETrendData(
                date: date,
                averageRPE: data.rpeSum / Double(data.rpeCount),
                sessionCount: data.sessionCount,
                totalLoad: data.loadSum
            )
        }.sorted { $0.date < $1.date }
    }
    
    // MARK: - Attendance Analytics
    
    func getAttendanceData(filters: DashboardFilters) async -> [AttendanceData] {
        let sessions = await getFilteredSessions(filters: filters)
        let calendar = Calendar.current
        
        // Group attendances by day
        var dailyAttendance: [Date: (present: Int, total: Int)] = [:]
        
        for session in sessions {
            let dayKey = calendar.startOfDay(for: session.date)
            let presentCount = session.presentCount
            let totalCount = session.participantCount
            
            let current = dailyAttendance[dayKey] ?? (0, 0)
            dailyAttendance[dayKey] = (
                present: current.present + presentCount,
                total: current.total + totalCount
            )
        }
        
        return dailyAttendance.map { date, data in
            let rate = data.total > 0 ? Double(data.present) / Double(data.total) : 0
            return AttendanceData(
                date: date,
                presentCount: data.present,
                totalCount: data.total,
                attendanceRate: rate
            )
        }.sorted { $0.date < $1.date }
    }
    
    // MARK: - PB Rate Analytics
    
    func getPBRateData(filters: DashboardFilters) async -> [PBRateData] {
        let sessions = await getFilteredSessions(filters: filters)
        let calendar = Calendar.current
        
        // Group by week for PB tracking
        var weeklyPBData: [Date: (pbCount: Int, totalAttempts: Int)] = [:]
        
        for session in sessions {
            let weekStart = calendar.dateInterval(of: .weekOfYear, for: session.date)?.start ?? session.date
            let weekKey = calendar.startOfWeek(for: weekStart)
            
            let pbCount = session.splits.filter { $0.isPersonalBest }.count
            let totalAttempts = session.splits.count
            
            let current = weeklyPBData[weekKey] ?? (0, 0)
            weeklyPBData[weekKey] = (
                pbCount: current.pbCount + pbCount,
                totalAttempts: current.totalAttempts + totalAttempts
            )
        }
        
        return weeklyPBData.map { week, data in
            let rate = data.totalAttempts > 0 ? Double(data.pbCount) / Double(data.totalAttempts) : 0
            return PBRateData(
                date: week,
                pbCount: data.pbCount,
                totalAttempts: data.totalAttempts,
                pbRate: rate
            )
        }.sorted { $0.date < $1.date }
    }
    
    // MARK: - Dashboard Summary
    
    func getDashboardSummary(filters: DashboardFilters) async -> DashboardSummary {
        let sessions = await getFilteredSessions(filters: filters)
        
        let totalSessions = sessions.count
        let totalDistance = sessions.reduce(0) { $0 + $1.calculatedTotalDistance }
        let averageAttendance = sessions.isEmpty ? 0 : sessions.reduce(0) { $0 + $1.attendanceRate } / Double(sessions.count)
        
        let rpeValues = sessions.compactMap { $0.averageRPE }
        let averageRPE = rpeValues.isEmpty ? nil : rpeValues.reduce(0, +) / Double(rpeValues.count)
        
        let totalLoad = sessions.reduce(0) { $0 + $1.sets.reduce(0) { $0 + $1.load } }
        
        let pbCount = sessions.reduce(0) { $0 + $1.splits.filter { $0.isPersonalBest }.count }
        
        // Most active zone
        var zoneCounts: [TrainingZone: Int] = [:]
        for session in sessions {
            for set in session.sets {
                zoneCounts[set.zone, default: 0] += 1
            }
        }
        let mostActiveZone = zoneCounts.max(by: { $0.value < $1.value })?.key
        
        // Most used stroke
        var strokeCounts: [Stroke: Int] = [:]
        for session in sessions {
            for set in session.sets {
                strokeCounts[set.stroke, default: 0] += 1
            }
        }
        let mostUsedStroke = strokeCounts.max(by: { $0.value < $1.value })?.key
        
        return DashboardSummary(
            totalSessions: totalSessions,
            totalDistance: totalDistance,
            averageAttendance: averageAttendance,
            averageRPE: averageRPE,
            totalLoad: totalLoad,
            pbCount: pbCount,
            mostActiveZone: mostActiveZone,
            mostUsedStroke: mostUsedStroke
        )
    }
    
    // MARK: - Helper Methods
    
    private func getFilteredSessions(filters: DashboardFilters) async -> [Session] {
        var descriptor = FetchDescriptor<Session>()
        
        // Apply date filter
        let dateInterval = filters.dateRange.dateInterval
        descriptor.predicate = #Predicate<Session> { session in
            session.date >= dateInterval.start && session.date <= dateInterval.end
        }
        
        do {
            var sessions = try modelContext.fetch(descriptor)
            
            // Apply athlete filter
            if let athlete = filters.selectedAthlete {
                sessions = sessions.filter { $0.athlete?.id == athlete.id }
            }
            
            // Apply team filter
            if let team = filters.selectedTeam {
                sessions = sessions.filter { $0.team?.id == team.id }
            }
            
            return sessions
        } catch {
            print("Error fetching sessions: \(error)")
            return []
        }
    }
}

// MARK: - Calendar Extensions

extension Calendar {
    func startOfWeek(for date: Date) -> Date {
        let components = dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return self.date(from: components) ?? date
    }
    
    func startOfDay(for date: Date) -> Date {
        let components = dateComponents([.year, .month, .day], from: date)
        return self.date(from: components) ?? date
    }
}
