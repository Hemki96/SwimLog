import XCTest
import SwiftData
@testable import SwimLogPro

final class SwimLogProTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    
    override func setUpWithError() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: Session.self, TrainingSet.self, Athlete.self, Split.self, configurations: config)
        modelContext = ModelContext(modelContainer)
    }
    
    override func tearDownWithError() throws {
        modelContainer = nil
        modelContext = nil
    }
    
    // MARK: - Test Sets Meters Calculation
    
    func testSetsMeters() throws {
        // Given: A session with multiple sets
        let session = Session(durationMin: 90, totalMeters: 0)
        modelContext.insert(session)
        
        let set1 = TrainingSet(session: session, order: 1, reps: 8, distance: 100, stroke: .FR, intensityZone: .A2)
        let set2 = TrainingSet(session: session, order: 2, reps: 4, distance: 200, stroke: .BK, intensityZone: .EN2)
        let set3 = TrainingSet(session: session, order: 3, reps: 10, distance: 50, stroke: .BR, intensityZone: .A1)
        
        modelContext.insert(set1)
        modelContext.insert(set2)
        modelContext.insert(set3)
        
        // When: Calculate total meters
        let totalMeters = PaceUtils.calculateTotalDistance(from: session.sets)
        
        // Then: Should equal sum of reps × distance
        let expectedMeters = (8 * 100) + (4 * 200) + (10 * 50)
        XCTAssertEqual(totalMeters, expectedMeters, "Total meters should equal sum of all sets")
        
        // Verify PaceUtils integration
        XCTAssertEqual(totalMeters, 1800, "Expected 1800 meters total")
    }
    
    // MARK: - Test Session Load Calculation
    
    func testSessionLoad() throws {
        // Given: Sessions with different RPE and duration values
        let session1 = Session(durationMin: 60, rpe: 5)
        let session2 = Session(durationMin: 90, rpe: 8)
        let session3 = Session(durationMin: 120, rpe: 7)
        let session4 = Session(durationMin: 45, rpe: nil) // No RPE
        
        modelContext.insert(session1)
        modelContext.insert(session2)
        modelContext.insert(session3)
        modelContext.insert(session4)
        
        // When: Calculate session loads
        let load1 = session1.sessionLoad
        let load2 = session2.sessionLoad
        let load3 = session3.sessionLoad
        let load4 = session4.sessionLoad
        
        // Then: Should equal RPE × duration
        XCTAssertEqual(load1, 300, "Session 1 load should be 5 × 60 = 300")
        XCTAssertEqual(load2, 720, "Session 2 load should be 8 × 90 = 720")
        XCTAssertEqual(load3, 840, "Session 3 load should be 7 × 120 = 840")
        XCTAssertEqual(load4, 0, "Session 4 load should be 0 when RPE is nil")
        
        // Test PaceUtils integration
        XCTAssertEqual(PaceUtils.calculateTrainingLoad(rpe: 6, durationMin: 75), 450, "PaceUtils should calculate 6 × 75 = 450")
    }
    
    // MARK: - Test Split Save
    
    func testSplitSave() throws {
        // Given: A session, athlete, and training set
        let session = Session(durationMin: 90)
        let athlete = Athlete(name: "Test Athlete")
        let set = TrainingSet(session: session, order: 1, reps: 8, distance: 100, stroke: .FR, intensityZone: .A2)
        
        modelContext.insert(session)
        modelContext.insert(athlete)
        modelContext.insert(set)
        
        // When: Create and save a split
        let split = Split(
            session: session,
            set: set,
            athlete: athlete,
            repIndex: 3,
            timeMs: 65000,
            strokeRate: 50,
            notes: "Test split"
        )
        
        modelContext.insert(split)
        try modelContext.save()
        
        // Then: Split should be saved with correct relationships
        XCTAssertNotNil(split.id, "Split should have an ID")
        XCTAssertEqual(split.session?.id, session.id, "Split should reference correct session")
        XCTAssertEqual(split.set?.id, set.id, "Split should reference correct set")
        XCTAssertEqual(split.athlete?.id, athlete.id, "Split should reference correct athlete")
        XCTAssertEqual(split.repIndex, 3, "Split should have correct rep index")
        XCTAssertEqual(split.timeMs, 65000, "Split should have correct time")
        XCTAssertEqual(split.strokeRate, 50, "Split should have correct stroke rate")
        XCTAssertEqual(split.notes, "Test split", "Split should have correct notes")
        
        // Verify session contains the split
        XCTAssertTrue(session.splits.contains(split), "Session should contain the split")
    }
    
    // MARK: - Test Edge Cases
    
    func testEmptySetsCalculation() throws {
        // Given: Session with no sets
        let session = Session(durationMin: 90)
        modelContext.insert(session)
        
        // When: Calculate total meters
        let totalMeters = PaceUtils.calculateTotalDistance(from: session.sets)
        
        // Then: Should be 0
        XCTAssertEqual(totalMeters, 0, "Empty sets should result in 0 total meters")
    }
    
    func testNilRPELoadCalculation() throws {
        // Given: Session with nil RPE
        let session = Session(durationMin: 90, rpe: nil)
        modelContext.insert(session)
        
        // When: Calculate session load
        let load = session.sessionLoad
        
        // Then: Should be 0
        XCTAssertEqual(load, 0, "Nil RPE should result in 0 session load")
    }
    
    func testLargeNumbers() throws {
        // Given: Session with large numbers
        let session = Session(durationMin: 180, rpe: 10)
        modelContext.insert(session)
        
        let set = TrainingSet(session: session, order: 1, reps: 100, distance: 1000, stroke: .FR, intensityZone: .SP)
        modelContext.insert(set)
        
        // When: Calculate metrics
        let totalMeters = PaceUtils.calculateTotalDistance(from: session.sets)
        let load = session.sessionLoad
        
        // Then: Should handle large numbers correctly
        XCTAssertEqual(totalMeters, 100000, "Large numbers should be calculated correctly")
        XCTAssertEqual(load, 1800, "Large load should be calculated correctly")
    }
}
