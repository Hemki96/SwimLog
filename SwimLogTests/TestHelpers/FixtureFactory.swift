import Foundation
import SwiftData
@testable import SwimLog

/// Factory for creating test fixtures and sample data
/// Provides consistent test data for unit and UI tests
@MainActor
final class FixtureFactory {
    
    // MARK: - Team Fixtures
    
    static func createTeam(
        name: String = "Test Team",
        in context: ModelContext? = nil
    ) -> Team {
        let team = Team(name: name)
        
        if let context = context {
            context.insert(team)
        }
        
        return team
    }
    
    // MARK: - Athlete Fixtures
    
    static func createAthlete(
        firstName: String = "Max",
        lastName: String = "Mustermann",
        dateOfBirth: Date = Calendar.current.date(byAdding: .year, value: -16, to: Date()) ?? Date(),
        team: Team? = nil,
        in context: ModelContext? = nil
    ) -> Athlete {
        let athlete = Athlete(
            firstName: firstName,
            lastName: lastName,
            dateOfBirth: dateOfBirth
        )
        
        if let team = team {
            athlete.teams.append(team)
        }
        
        // Add some personal bests
        athlete.personalBest["50m Freestyle"] = 25.50
        athlete.personalBest["100m Freestyle"] = 55.30
        athlete.personalBest["50m Backstroke"] = 32.10
        
        if let context = context {
            context.insert(athlete)
        }
        
        return athlete
    }
    
    // MARK: - Session Fixtures
    
    static func createSession(
        title: String = "Test Training",
        date: Date = Date(),
        duration: TimeInterval = 5400, // 90 minutes
        team: Team? = nil,
        in context: ModelContext? = nil
    ) -> Session {
        let session = Session(
            date: date,
            title: title,
            duration: duration,
            team: team
        )
        
        session.notes = "Test session for unit testing"
        session.totalDistance = 2000.0
        session.sessionLoad = 450.0
        
        if let context = context {
            context.insert(session)
        }
        
        return session
    }
    
    static func createSessions(count: Int = 10, team: Team? = nil, in context: ModelContext? = nil) -> [Session] {
        let sessionTitles = [
            "Grundlagenausdauer 1", "Techniktraining", "Tempotraining", "Kraftausdauer",
            "Sprint Training", "Wettkampfvorbereitung", "Regenerationstraining", "Vielseitigkeit"
        ]
        
        return (0..<count).map { index in
            let title = sessionTitles[index % sessionTitles.count]
            let date = Calendar.current.date(byAdding: .day, value: -index, to: Date()) ?? Date()
            let duration = TimeInterval(4800 + (index * 300)) // 80-130 minutes
            
            return createSession(
                title: title,
                date: date,
                duration: duration,
                team: team,
                in: context
            )
        }
    }
    
    // MARK: - TrainingSet Fixtures
    
    static func createTrainingSet(
        distance: Double = 100.0,
        repetitions: Int = 4,
        stroke: Stroke = .freestyle,
        zone: TrainingZone = .aerobic,
        rest: TimeInterval = 15.0,
        session: Session? = nil,
        in context: ModelContext? = nil
    ) -> TrainingSet {
        let set = TrainingSet(
            order: 1,
            reps: repetitions,
            distance: distance,
            stroke: stroke,
            zone: zone,
            rest: rest,
            session: session
        )
        
        set.targetPace = 75.0 // 1:15 per 100m
        set.actualTime = 300.0 // 5:00 total
        set.rpe = 6.5
        set.notes = "Test set for unit testing"
        
        if let context = context {
            context.insert(set)
        }
        
        return set
    }
    
    // MARK: - Test Data Cleanup
    
    /// Removes all test data from the context
    static func cleanupTestData(in context: ModelContext) {
        do {
            // Delete all entities in reverse dependency order
            try context.delete(model: Split.self)
            try context.delete(model: Attendance.self)
            try context.delete(model: TrainingSet.self)
            try context.delete(model: Session.self)
            try context.delete(model: Athlete.self)
            try context.delete(model: Team.self)
            try context.delete(model: Note.self)
            
            try context.save()
        } catch {
            print("Failed to cleanup test data: \(error)")
        }
    }
}
