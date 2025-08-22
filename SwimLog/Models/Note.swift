//
//  Note.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var title: String
    var content: String
    var category: NoteCategory
    var priority: NotePriority
    var isPrivate: Bool
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    var athlete: Athlete?
    
    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        category: NoteCategory = .general,
        priority: NotePriority = .medium,
        isPrivate: Bool = false,
        athlete: Athlete? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.category = category
        self.priority = priority
        self.isPrivate = isPrivate
        self.athlete = athlete
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

enum NoteCategory: String, CaseIterable, Codable {
    case general = "General"
    case technique = "Technique"
    case performance = "Performance"
    case medical = "Medical"
    case nutrition = "Nutrition"
    case mental = "Mental"
    
    var displayName: String {
        return self.rawValue
    }
    
    var icon: String {
        switch self {
        case .general: return "note.text"
        case .technique: return "figure.swimming"
        case .performance: return "chart.line.uptrend.xyaxis"
        case .medical: return "cross.case"
        case .nutrition: return "leaf"
        case .mental: return "brain.head.profile"
        }
    }
}

enum NotePriority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    
    var displayName: String {
        return self.rawValue
    }
    
    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "blue"
        case .high: return "orange"
        case .urgent: return "red"
        }
    }
}

extension Note {
    var isRecent: Bool {
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return createdAt >= sevenDaysAgo
    }
    
    var isOverdue: Bool {
        // For high/urgent priority notes older than 3 days
        guard priority == .high || priority == .urgent else { return false }
        let threeDaysAgo = Calendar.current.date(byAdding: .day, value: -3, to: Date()) ?? Date()
        return createdAt <= threeDaysAgo
    }
}
