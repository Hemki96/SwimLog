//
//  Attendance.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import SwiftData

@Model
final class Attendance {
    var id: UUID
    var isPresent: Bool
    var arrivalTime: Date?
    var departureTime: Date?
    var notes: String?
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    var athlete: Athlete?
    var session: Session?
    
    init(
        id: UUID = UUID(),
        isPresent: Bool = true,
        arrivalTime: Date? = nil,
        departureTime: Date? = nil,
        notes: String? = nil,
        athlete: Athlete? = nil,
        session: Session? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.isPresent = isPresent
        self.arrivalTime = arrivalTime
        self.departureTime = departureTime
        self.notes = notes
        self.athlete = athlete
        self.session = session
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension Attendance {
    var duration: TimeInterval? {
        guard let arrival = arrivalTime, let departure = departureTime else { return nil }
        return departure.timeIntervalSince(arrival)
    }
    
    var isLate: Bool {
        guard let arrival = arrivalTime, let session = session else { return false }
        // Consider late if arrival is more than 15 minutes after session start
        let lateThreshold: TimeInterval = 15 * 60
        return arrival.timeIntervalSince(session.date) > lateThreshold
    }
    
    var isEarlyDeparture: Bool {
        guard let departure = departureTime, let session = session else { return false }
        // Consider early departure if leaving more than 15 minutes before expected end
        let earlyThreshold: TimeInterval = 15 * 60
        let expectedEnd = session.date.addingTimeInterval(session.duration ?? 0)
        return expectedEnd.timeIntervalSince(departure) > earlyThreshold
    }
}
