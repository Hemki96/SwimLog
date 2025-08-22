//
//  Session.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import SwiftData

@Model
final class Session {
    var id: UUID
    var date: Date
    var title: String
    var sessionDescription: String?
    var location: String?
    var duration: TimeInterval?
    var totalDistance: Double?
    var sessionLoad: Double? // RPE-based load calculation
    var notes: String?
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    var athlete: Athlete?
    
    var team: Team?
    
    var sets: [TrainingSet] = []
    
    @Relationship(deleteRule: .cascade, inverse: \Attendance.session)
    var attendances: [Attendance] = []
    
    var splits: [Split] = []
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        title: String,
        sessionDescription: String? = nil,
        location: String? = nil,
        duration: TimeInterval? = nil,
        totalDistance: Double? = nil,
        sessionLoad: Double? = nil,
        notes: String? = nil,
        athlete: Athlete? = nil,
        team: Team? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.sessionDescription = sessionDescription
        self.location = location
        self.duration = duration
        self.totalDistance = totalDistance
        self.sessionLoad = sessionLoad
        self.notes = notes
        self.athlete = athlete
        self.team = team
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension Session {
    var participantCount: Int {
        attendances.count
    }
    
    var presentCount: Int {
        attendances.filter { $0.isPresent }.count
    }
    
    var attendanceRate: Double {
        guard participantCount > 0 else { return 0.0 }
        return Double(presentCount) / Double(participantCount)
    }
    
    var calculatedTotalDistance: Double {
        sets.reduce(0) { $0 + $1.totalDistance }
    }
    
    var calculatedDuration: TimeInterval {
        sets.reduce(0) { $0 + $1.totalTime }
    }
    
    var averageRPE: Double? {
        let rpeValues = sets.compactMap { $0.rpe }
        guard !rpeValues.isEmpty else { return nil }
        return rpeValues.reduce(0, +) / Double(rpeValues.count)
    }
    
    var zoneDistribution: [TrainingZone: Int] {
        var distribution: [TrainingZone: Int] = [:]
        for zone in TrainingZone.allCases {
            distribution[zone] = sets.filter { $0.zone == zone }.count
        }
        return distribution
    }
}
