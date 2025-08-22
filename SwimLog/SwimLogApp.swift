//
//  SwimLogApp.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import SwiftUI
import SwiftData

@main
struct SwimLogApp: App {
    let modelContainer: ModelContainer
    
    init() {
        do {
            modelContainer = try ModelContainer(
                for: Athlete.self, Team.self, Session.self, TrainingSet.self, 
                Attendance.self, Split.self, Note.self, SessionTemplate.self, SetTemplate.self
            )
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(modelContainer)
    }
}
