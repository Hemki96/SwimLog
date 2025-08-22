//
//  Athlete.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import SwiftData

@Model
final class Athlete {
    var id: UUID
    var name: String
    var age: Int
    var primaryDiscipline: String?
    var notes: String?
    var personalBests: [String] = []
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    var team: Team?
    var sessions: [Session] = []
    var attendances: [Attendance] = []
    var athleteNotes: [Note] = []
    
    init(
        id: UUID = UUID(),
        name: String,
        age: Int,
        primaryDiscipline: String? = nil,
        notes: String? = nil,
        team: Team? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.age = age
        self.primaryDiscipline = primaryDiscipline
        self.notes = notes
        self.team = team
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension Athlete {
    var isActive: Bool {
        // Consider active if has sessions in last 30 days
        let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        return sessions.contains { $0.date >= thirtyDaysAgo }
    }
}
