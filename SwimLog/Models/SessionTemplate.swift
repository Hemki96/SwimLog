import Foundation
import SwiftData

@Model
final class SessionTemplate {
    var id: UUID
    var name: String
    var templateDescription: String?
    var category: String?
    var estimatedDuration: Int // in minutes
    var sets: [SetTemplate]
    var createdAt: Date
    var updatedAt: Date
    var isFavorite: Bool
    
    init(
        name: String,
        templateDescription: String? = nil,
        category: String? = nil,
        estimatedDuration: Int = 60,
        sets: [SetTemplate] = []
    ) {
        self.id = UUID()
        self.name = name
        self.templateDescription = templateDescription
        self.category = category
        self.estimatedDuration = estimatedDuration
        self.sets = sets
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isFavorite = false
    }
    
    func createSession(from date: Date = Date()) -> Session {
        let session = Session(
            title: name,
            sessionDescription: templateDescription,
            notes: category
        )
        
        // Create sets from templates
        for (index, setTemplate) in sets.enumerated() {
            let trainingSet = TrainingSet(
                order: index,
                reps: setTemplate.repetitions,
                distance: Double(setTemplate.distance ?? 0),
                stroke: Stroke(rawValue: setTemplate.stroke ?? "Freestyle") ?? .freestyle,
                rest: TimeInterval(setTemplate.restInterval ?? 0),
                targetPace: setTemplate.targetTime,
                notes: setTemplate.setDescription
            )
            session.sets.append(trainingSet)
        }
        
        return session
    }
}

extension SessionTemplate: Identifiable {}

extension SessionTemplate: Hashable {
    static func == (lhs: SessionTemplate, rhs: SessionTemplate) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
