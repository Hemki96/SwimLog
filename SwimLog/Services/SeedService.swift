//
//  SeedService.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import Foundation
import SwiftData

@MainActor
class SeedService: ObservableObject {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func seedDemoData() async {
        // Check if data already exists
        let athleteDescriptor = FetchDescriptor<Athlete>()
        let existingAthletes = try? modelContext.fetch(athleteDescriptor)
        
        guard existingAthletes?.isEmpty ?? true else {
            print("Demo data already exists, skipping seed")
            return
        }
        
        print("Seeding demo data...")
        
        // Create teams
        let competitiveTeam = Team(
            name: "Competitive Team",
            teamDescription: "Elite competitive swimmers",
            ageGroup: "15-18",
            level: .competitive
        )
        
        let recreationalTeam = Team(
            name: "Recreational Team",
            teamDescription: "Recreational swimmers",
            ageGroup: "All Ages",
            level: .recreational
        )
        
        modelContext.insert(competitiveTeam)
        modelContext.insert(recreationalTeam)
        
        // Create athletes
        let athletes = [
            Athlete(
                name: "Max Müller",
                age: 16,
                primaryDiscipline: "Freistil"
            ),
            Athlete(
                name: "Anna Schmidt",
                age: 17,
                primaryDiscipline: "Rücken"
            ),
            Athlete(
                name: "Tom Weber",
                age: 15,
                primaryDiscipline: "Brust"
            ),
            Athlete(
                name: "Lisa Fischer",
                age: 14,
                primaryDiscipline: "Schmetterling"
            )
        ]
        
        for athlete in athletes {
            modelContext.insert(athlete)
        }
        
        // Assign athletes to teams
        competitiveTeam.athletes = [athletes[0], athletes[1]]
        recreationalTeam.athletes = [athletes[2], athletes[3]]
        
        // Create sessions with sets
        let sessions = createDemoSessions(athletes: athletes, teams: [competitiveTeam, recreationalTeam])
        
        for session in sessions {
            modelContext.insert(session)
        }
        
        // Create attendances
        createDemoAttendances(sessions: sessions, athletes: athletes)
        
        // Create notes
        createDemoNotes(athletes: athletes)
        
        try? modelContext.save()
        print("Demo data seeded successfully")
    }
    
    private func createDemoSessions(athletes: [Athlete], teams: [Team]) -> [Session] {
        let calendar = Calendar.current
        let now = Date()
        
        var sessions: [Session] = []
        
        // Create sessions for the last 4 weeks
        for weekOffset in 0..<4 {
            let weekStart = calendar.date(byAdding: .weekOfYear, value: -weekOffset, to: now) ?? now
            
            // Create 3-4 sessions per week
            for sessionIndex in 0..<Int.random(in: 3...4) {
                let sessionDate = calendar.date(byAdding: .day, value: sessionIndex * 2, to: weekStart) ?? weekStart
                
                let session = Session(
                    date: sessionDate,
                    title: "Training Session \(weekOffset + 1).\(sessionIndex + 1)",
                    sessionDescription: "Regular training session",
                    location: "Main Pool",
                    athlete: athletes.randomElement(),
                    team: teams.randomElement()
                )
                
                // Create sets for this session
                let sets = createDemoSets(for: session)
                session.sets = sets
                
                sessions.append(session)
            }
        }
        
        return sessions
    }
    
    private func createDemoSets(for session: Session) -> [TrainingSet] {
        var sets: [TrainingSet] = []
        let strokes: [Stroke] = [.freestyle, .backstroke, .breaststroke, .butterfly]
        let zones: [TrainingZone] = [.recovery, .aerobic, .threshold, .anaerobic, .sprint]
        let equipment: [Equipment] = [.none, .fins, .paddles, .pullBuoy, .kickboard]
        
        for setIndex in 0..<Int.random(in: 6...10) {
            let stroke = strokes.randomElement() ?? .freestyle
            let zone = zones.randomElement() ?? .aerobic
            let distance = [25, 50, 100, 200, 400].randomElement() ?? 100
            let reps = [1, 2, 4, 6, 8, 10].randomElement() ?? 4
            let rest = TimeInterval([0, 15, 30, 45, 60].randomElement() ?? 30)
            let equipmentList = [equipment.randomElement() ?? .none]
            
            let set = TrainingSet(
                order: setIndex + 1,
                reps: reps,
                distance: Double(distance),
                stroke: stroke,
                zone: zone,
                rest: rest,
                equipment: equipmentList,
                targetPace: Double.random(in: 60...120),
                actualTime: Double.random(in: 30...180),
                rpe: Double.random(in: 5...9),
                notes: setIndex % 3 == 0 ? "Focus on technique" : nil,
                session: session
            )
            
            sets.append(set)
        }
        
        return sets
    }
    
    private func createDemoAttendances(sessions: [Session], athletes: [Athlete]) {
        for session in sessions {
            for athlete in athletes {
                let isPresent = Bool.random()
                let attendance = Attendance(
                    isPresent: isPresent,
                    arrivalTime: isPresent ? session.date.addingTimeInterval(Double.random(in: -900...900)) : nil,
                    departureTime: isPresent ? session.date.addingTimeInterval(Double.random(in: 1800...7200)) : nil,
                    athlete: athlete,
                    session: session
                )
                modelContext.insert(attendance)
            }
        }
    }
    
    private func createDemoNotes(athletes: [Athlete]) {
        let noteCategories: [NoteCategory] = [.general, .technique, .performance, .medical]
        let notePriorities: [NotePriority] = [.low, .medium, .high]
        
        for athlete in athletes {
            let noteCount = Int.random(in: 1...3)
            
            for _ in 0..<noteCount {
                let note = Note(
                    title: "Note for \(athlete.name)",
                    content: "This is a sample note for \(athlete.name) regarding their training progress and areas for improvement.",
                    category: noteCategories.randomElement() ?? .general,
                    priority: notePriorities.randomElement() ?? .medium,
                    isPrivate: Bool.random(),
                    athlete: athlete
                )
                modelContext.insert(note)
            }
        }
    }
}
