//
//  DashboardModels.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import SwiftUI

// MARK: - Dashboard Data Models

struct WeeklyVolumeData: Identifiable {
    let id = UUID()
    let week: Date
    let totalDistance: Double
    let totalSessions: Int
    let averageRPE: Double?
    let totalLoad: Double
}

struct ZoneDistributionData: Identifiable {
    let id = UUID()
    let zone: TrainingZone
    let count: Int
    let percentage: Double
    let distance: Double
}

struct RPETrendData: Identifiable {
    let id = UUID()
    let date: Date
    let averageRPE: Double
    let sessionCount: Int
    let totalLoad: Double
}

struct AttendanceData: Identifiable {
    let id = UUID()
    let date: Date
    let presentCount: Int
    let totalCount: Int
    let attendanceRate: Double
}

struct PBRateData: Identifiable {
    let id = UUID()
    let date: Date
    let pbCount: Int
    let totalAttempts: Int
    let pbRate: Double
}

// MARK: - Dashboard Filters

struct DashboardFilters {
    var selectedAthlete: Athlete?
    var selectedTeam: Team?
    var dateRange: DateRange = .lastMonth
    var includePrivateData: Bool = false
}

enum DateRange: Equatable, Hashable {
    case today
    case yesterday
    case lastWeek
    case lastMonth
    case last3Months
    case last6Months
    case lastYear
    case custom(start: Date, end: Date)
    
    static var allCases: [DateRange] {
        [.today, .yesterday, .lastWeek, .lastMonth, .last3Months, .last6Months, .lastYear]
    }
    
    var displayName: String {
        switch self {
        case .today: return "Heute"
        case .yesterday: return "Gestern"
        case .lastWeek: return "Letzte Woche"
        case .lastMonth: return "Letzter Monat"
        case .last3Months: return "Letzte 3 Monate"
        case .last6Months: return "Letzte 6 Monate"
        case .lastYear: return "Letztes Jahr"
        case .custom: return "Benutzerdefiniert"
        }
    }
    
    var dateInterval: DateInterval {
        let calendar = Calendar.current
        let now = Date()
        
        switch self {
        case .today:
            let start = calendar.startOfDay(for: now)
            return DateInterval(start: start, end: now)
        case .yesterday:
            let yesterday = calendar.date(byAdding: .day, value: -1, to: now) ?? now
            let start = calendar.startOfDay(for: yesterday)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? now
            return DateInterval(start: start, end: end)
        case .lastWeek:
            let start = calendar.date(byAdding: .weekOfYear, value: -1, to: now) ?? now
            return DateInterval(start: start, end: now)
        case .lastMonth:
            let start = calendar.date(byAdding: .month, value: -1, to: now) ?? now
            return DateInterval(start: start, end: now)
        case .last3Months:
            let start = calendar.date(byAdding: .month, value: -3, to: now) ?? now
            return DateInterval(start: start, end: now)
        case .last6Months:
            let start = calendar.date(byAdding: .month, value: -6, to: now) ?? now
            return DateInterval(start: start, end: now)
        case .lastYear:
            let start = calendar.date(byAdding: .year, value: -1, to: now) ?? now
            return DateInterval(start: start, end: now)
        case .custom(let start, let end):
            return DateInterval(start: start, end: end)
        }
    }
}

// MARK: - Dashboard Summary

struct DashboardSummary {
    let totalSessions: Int
    let totalDistance: Double
    let averageAttendance: Double
    let averageRPE: Double?
    let totalLoad: Double
    let pbCount: Int
    let mostActiveZone: TrainingZone?
    let mostUsedStroke: Stroke?
    
    static let empty = DashboardSummary(
        totalSessions: 0,
        totalDistance: 0,
        averageAttendance: 0,
        averageRPE: nil,
        totalLoad: 0,
        pbCount: 0,
        mostActiveZone: nil,
        mostUsedStroke: nil
    )
}

// MARK: - Chart Colors

extension Color {
    static let zoneColors: [TrainingZone: Color] = [
        .recovery: .green,
        .aerobic: .blue,
        .threshold: .orange,
        .anaerobic: .red,
        .sprint: .purple
    ]
    
    static let strokeColors: [Stroke: Color] = [
        .freestyle: .blue,
        .backstroke: .green,
        .breaststroke: .orange,
        .butterfly: .red,
        .individualMedley: .purple,
        .mixed: .gray
    ]
}
