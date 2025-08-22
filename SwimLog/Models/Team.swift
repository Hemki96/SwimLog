//
//  Team.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import SwiftData

@Model
final class Team {
    var id: UUID
    var name: String
    var teamDescription: String?
    var ageGroup: String?
    var level: TeamLevel
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    var athletes: [Athlete] = []
    var sessions: [Session] = []
    
    init(
        id: UUID = UUID(),
        name: String,
        teamDescription: String? = nil,
        ageGroup: String? = nil,
        level: TeamLevel = .recreational,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.teamDescription = teamDescription
        self.ageGroup = ageGroup
        self.level = level
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

enum TeamLevel: String, CaseIterable, Codable {
    case recreational = "Recreational"
    case competitive = "Competitive"
    case elite = "Elite"
    case masters = "Masters"
    
    var displayName: String {
        return self.rawValue
    }
}

extension Team {
    var athleteCount: Int {
        athletes.count
    }
    
    var activeAthleteCount: Int {
        athletes.filter { $0.isActive }.count
    }
    
    var isActive: Bool {
        activeAthleteCount > 0
    }
}
