//
//  TrainingSet.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import SwiftData

@Model
final class TrainingSet {
    var id: UUID
    var order: Int
    var reps: Int
    var distance: Double // in meters
    var stroke: Stroke
    var zone: TrainingZone
    var rest: TimeInterval
    var equipment: [Equipment]
    var targetPace: TimeInterval? // target time per 100m
    var actualTime: TimeInterval?
    var rpe: Double? // Rate of Perceived Exertion (1-10)
    var notes: String?
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    var session: Session?
    
    var splits: [Split] = []
    
    init(
        id: UUID = UUID(),
        order: Int,
        reps: Int,
        distance: Double,
        stroke: Stroke = .freestyle,
        zone: TrainingZone = .aerobic,
        rest: TimeInterval = 0,
        equipment: [Equipment] = [],
        targetPace: TimeInterval? = nil,
        actualTime: TimeInterval? = nil,
        rpe: Double? = nil,
        notes: String? = nil,
        session: Session? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.order = order
        self.reps = reps
        self.distance = distance
        self.stroke = stroke
        self.zone = zone
        self.rest = rest
        self.equipment = equipment
        self.targetPace = targetPace
        self.actualTime = actualTime
        self.rpe = rpe
        self.notes = notes
        self.session = session
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

enum Stroke: String, CaseIterable, Codable {
    case freestyle = "Freestyle"
    case backstroke = "Backstroke"
    case breaststroke = "Breaststroke"
    case butterfly = "Butterfly"
    case individualMedley = "IM"
    case mixed = "Mixed"
    
    var displayName: String {
        return self.rawValue
    }
    
    var shortName: String {
        switch self {
        case .freestyle: return "Free"
        case .backstroke: return "Back"
        case .breaststroke: return "Breast"
        case .butterfly: return "Fly"
        case .individualMedley: return "IM"
        case .mixed: return "Mixed"
        }
    }
}

enum TrainingZone: String, CaseIterable, Codable {
    case recovery = "Recovery"
    case aerobic = "Aerobic"
    case threshold = "Threshold"
    case anaerobic = "Anaerobic"
    case sprint = "Sprint"
    
    var displayName: String {
        return self.rawValue
    }
    
    var color: String {
        switch self {
        case .recovery: return "green"
        case .aerobic: return "blue"
        case .threshold: return "orange"
        case .anaerobic: return "red"
        case .sprint: return "purple"
        }
    }
}

enum Equipment: String, CaseIterable, Codable {
    case fins = "Fins"
    case paddles = "Paddles"
    case pullBuoy = "Pull Buoy"
    case kickboard = "Kickboard"
    case snorkel = "Snorkel"
    case resistanceBand = "Resistance Band"
    case none = "None"
    
    var displayName: String {
        return self.rawValue
    }
}

extension TrainingSet {
    var totalDistance: Double {
        Double(reps) * distance
    }
    
    var totalTime: TimeInterval {
        actualTime ?? 0
    }
    
    var pacePer100m: TimeInterval? {
        guard actualTime != nil, distance > 0 else { return nil }
        return (actualTime! / totalDistance) * 100
    }
    
    var isCompleted: Bool {
        actualTime != nil
    }
    
    var isOnTarget: Bool? {
        guard let targetPace = targetPace, let actualPace = pacePer100m else { return nil }
        let tolerance: TimeInterval = 5.0 // 5 seconds tolerance
        return abs(actualPace - targetPace) <= tolerance
    }
    
    var load: Double {
        guard let rpe = rpe else { return 0.0 }
        return rpe * totalDistance / 100.0 // RPE * distance / 100
    }
}
