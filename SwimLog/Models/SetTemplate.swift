import Foundation
import SwiftData

@Model
final class SetTemplate {
    var id: UUID
    var name: String
    var setDescription: String?
    var distance: Int?
    var stroke: String?
    var repetitions: Int
    var restInterval: Int? // in seconds
    var targetTime: TimeInterval? // in seconds
    var intensity: TrainingIntensity
    var createdAt: Date
    var updatedAt: Date
    var isFavorite: Bool
    
    init(
        name: String,
        setDescription: String? = nil,
        distance: Int? = nil,
        stroke: String? = nil,
        repetitions: Int = 1,
        restInterval: Int? = nil,
        targetTime: TimeInterval? = nil,
        intensity: TrainingIntensity = .moderate
    ) {
        self.id = UUID()
        self.name = name
        self.setDescription = setDescription
        self.distance = distance
        self.stroke = stroke
        self.repetitions = repetitions
        self.restInterval = restInterval
        self.targetTime = targetTime
        self.intensity = intensity
        self.createdAt = Date()
        self.updatedAt = Date()
        self.isFavorite = false
    }
    
    func createTrainingSet() -> TrainingSet {
        return TrainingSet(
            order: 0,
            reps: repetitions,
            distance: Double(distance ?? 0),
            stroke: Stroke(rawValue: stroke ?? "Freestyle") ?? .freestyle,
            rest: TimeInterval(restInterval ?? 0),
            targetPace: targetTime,
            notes: setDescription
        )
    }
}

enum TrainingIntensity: String, CaseIterable, Codable {
    case easy = "Einfach"
    case moderate = "Moderat"
    case hard = "Schwer"
    case veryHard = "Sehr schwer"
    case maximum = "Maximum"
    
    var color: String {
        switch self {
        case .easy: return "green"
        case .moderate: return "blue"
        case .hard: return "orange"
        case .veryHard: return "red"
        case .maximum: return "purple"
        }
    }
}

extension SetTemplate: Identifiable {}

extension SetTemplate: Hashable {
    static func == (lhs: SetTemplate, rhs: SetTemplate) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
