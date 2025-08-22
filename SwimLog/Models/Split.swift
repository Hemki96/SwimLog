//
//  Split.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import SwiftData

@Model
final class Split {
    var id: UUID
    var splitNumber: Int
    var distance: Double // distance at this split
    var time: TimeInterval
    var pace: TimeInterval? // pace per 100m for this split
    var notes: String?
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    var session: Session?
    var set: TrainingSet?
    
    init(
        id: UUID = UUID(),
        splitNumber: Int,
        distance: Double,
        time: TimeInterval,
        pace: TimeInterval? = nil,
        notes: String? = nil,
        session: Session? = nil,
        set: TrainingSet? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.splitNumber = splitNumber
        self.distance = distance
        self.time = time
        self.pace = pace
        self.notes = notes
        self.session = session
        self.set = set
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension Split {
    var formattedTime: String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let hundredths = Int((time.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
    }
    
    var formattedPace: String? {
        guard let pace = pace else { return nil }
        let minutes = Int(pace) / 60
        let seconds = Int(pace) % 60
        let hundredths = Int((pace.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
    }
    
    var isPersonalBest: Bool {
        // This would need to be calculated based on athlete's PB data
        // For now, return false as placeholder
        return false
    }
}
