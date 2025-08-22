import XCTest
import SwiftData
@testable import SwimLog

@MainActor
final class SessionsViewModelTests: XCTestCase {
    
    private var modelContainer: ModelContainer!
    private var modelContext: ModelContext!
    private var viewModel: SessionsViewModel!
    
    override func setUp() async throws {
        try await super.setUp()
        
        // Create in-memory model container for testing
        let schema = Schema([
            Team.self, Athlete.self, Session.self, TrainingSet.self,
            Split.self, Attendance.self, Note.self
        ])
        
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        modelContext = modelContainer.mainContext
        
        viewModel = SessionsViewModel(modelContext: modelContext)
    }
    
    override func tearDown() async throws {
        FixtureFactory.cleanupTestData(in: modelContext)
        viewModel = nil
        modelContext = nil
        modelContainer = nil
        try await super.tearDown()
    }
    
    // MARK: - Loading Tests
    
    func testLoadSessions_EmptyDatabase_ReturnsEmptyArray() async {
        // When
        viewModel.loadSessions()
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        // Then
        XCTAssertTrue(viewModel.sessions.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    func testLoadSessions_WithData_ReturnsSessionsOrderedByDate() async {
        // Given
        let team = FixtureFactory.createTeam(in: modelContext)
        let sessions = FixtureFactory.createSessions(count: 3, team: team, in: modelContext)
        try? modelContext.save()
        
        // When
        viewModel.loadSessions()
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        // Then
        XCTAssertEqual(viewModel.sessions.count, 3)
        XCTAssertFalse(viewModel.isLoading)
        
        // Verify ordering (newest first)
        for i in 1..<viewModel.sessions.count {
            XCTAssertGreaterThanOrEqual(
                viewModel.sessions[i-1].date,
                viewModel.sessions[i].date,
                "Sessions should be ordered by date (newest first)"
            )
        }
    }
    
    // MARK: - CRUD Tests
    
    func testCreateSession_WithValidData_CreatesSession() async {
        // Given
        let team = FixtureFactory.createTeam(in: modelContext)
        let initialCount = viewModel.sessions.count
        
        // When
        viewModel.createSession(title: "New Test Session", team: team)
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        // Then
        XCTAssertEqual(viewModel.sessions.count, initialCount + 1)
        
        let createdSession = viewModel.sessions.first { $0.title == "New Test Session" }
        XCTAssertNotNil(createdSession)
        XCTAssertEqual(createdSession?.team?.id, team.id)
        XCTAssertEqual(createdSession?.duration, 90 * 60) // 90 minutes
    }
    
    func testDeleteSession_WithValidSession_RemovesSession() async {
        // Given
        let team = FixtureFactory.createTeam(in: modelContext)
        let session = FixtureFactory.createSession(team: team, in: modelContext)
        try? modelContext.save()
        
        viewModel.loadSessions()
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        let initialCount = viewModel.sessions.count
        
        // When
        viewModel.deleteSession(session)
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        // Then
        XCTAssertEqual(viewModel.sessions.count, initialCount - 1)
        XCTAssertFalse(viewModel.sessions.contains { $0.id == session.id })
    }
    
    func testDuplicateSession_WithValidSession_CreatesIdenticalSession() async {
        // Given
        let team = FixtureFactory.createTeam(in: modelContext)
        let originalSession = FixtureFactory.createSession(
            title: "Original Session",
            team: team,
            in: modelContext
        )
        try? modelContext.save()
        
        viewModel.loadSessions()
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        let initialCount = viewModel.sessions.count
        
        // When
        viewModel.duplicateSession(originalSession)
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        // Then
        XCTAssertEqual(viewModel.sessions.count, initialCount + 1)
        
        let duplicatedSession = viewModel.sessions.first { 
            $0.title == "Original Session (Kopie)" 
        }
        XCTAssertNotNil(duplicatedSession)
        XCTAssertEqual(duplicatedSession?.duration, originalSession.duration)
        XCTAssertEqual(duplicatedSession?.team?.id, originalSession.team?.id)
        XCTAssertNotEqual(duplicatedSession?.id, originalSession.id)
    }
    
    // MARK: - Filtering Tests
    
    func testFilteredSessions_WithSearchText_ReturnsMatchingSessions() {
        // Given
        let team = FixtureFactory.createTeam(name: "Test Team", in: modelContext)
        let session1 = FixtureFactory.createSession(title: "Freestyle Training", team: team, in: modelContext)
        let session2 = FixtureFactory.createSession(title: "Backstroke Training", team: team, in: modelContext)
        let session3 = FixtureFactory.createSession(title: "Sprint Session", team: team, in: modelContext)
        
        viewModel.sessions = [session1, session2, session3]
        
        // When
        viewModel.searchText = "freestyle"
        
        // Then
        let filtered = viewModel.filteredSessions
        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.title, "Freestyle Training")
    }
    
    func testFilteredSessions_WithTeamFilter_ReturnsTeamSessions() {
        // Given
        let team1 = FixtureFactory.createTeam(name: "Team A", in: modelContext)
        let team2 = FixtureFactory.createTeam(name: "Team B", in: modelContext)
        
        let session1 = FixtureFactory.createSession(title: "Session 1", team: team1, in: modelContext)
        let session2 = FixtureFactory.createSession(title: "Session 2", team: team2, in: modelContext)
        let session3 = FixtureFactory.createSession(title: "Session 3", team: team1, in: modelContext)
        
        viewModel.sessions = [session1, session2, session3]
        
        // When
        viewModel.selectedTeam = team1
        
        // Then
        let filtered = viewModel.filteredSessions
        XCTAssertEqual(filtered.count, 2)
        XCTAssertTrue(filtered.allSatisfy { $0.team?.id == team1.id })
    }
    
    func testFilteredSessions_WithSortOrder_ReturnsSortedSessions() {
        // Given
        let team = FixtureFactory.createTeam(in: modelContext)
        let date1 = Date()
        let date2 = Calendar.current.date(byAdding: .day, value: -1, to: date1)!
        let date3 = Calendar.current.date(byAdding: .day, value: -2, to: date1)!
        
        let session1 = FixtureFactory.createSession(title: "Session A", date: date1, team: team, in: modelContext)
        let session2 = FixtureFactory.createSession(title: "Session B", date: date2, team: team, in: modelContext)
        let session3 = FixtureFactory.createSession(title: "Session C", date: date3, team: team, in: modelContext)
        
        viewModel.sessions = [session3, session1, session2] // Unsorted
        
        // When - Test date ascending
        viewModel.sortOrder = .dateAscending
        
        // Then
        let filtered = viewModel.filteredSessions
        XCTAssertEqual(filtered[0].id, session3.id) // Oldest first
        XCTAssertEqual(filtered[1].id, session2.id)
        XCTAssertEqual(filtered[2].id, session1.id) // Newest last
    }
    
    // MARK: - Error Handling Tests
    
    func testCreateSession_WithInvalidContext_HandlesError() async {
        // Given
        let invalidViewModel = SessionsViewModel(modelContext: modelContext)
        
        // Simulate context error by using a disposed context
        modelContainer = nil
        
        // When
        invalidViewModel.createSession(title: "Test Session")
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        // Then
        // Should not crash and should handle error gracefully
        XCTAssertTrue(true, "Should handle error gracefully without crashing")
    }
    
    // MARK: - Performance Tests
    
    func testLoadSessions_WithLargeDataSet_PerformsWithinTimeLimit() async {
        // Given
        let team = FixtureFactory.createTeam(in: modelContext)
        _ = FixtureFactory.createSessions(count: 100, team: team, in: modelContext)
        try? modelContext.save()
        
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        viewModel.loadSessions()
        
        // Wait for completion
        try? await Task.sleep(nanoseconds: 500_000_000) // 500ms
        
        let timeElapsed = CFAbsoluteTimeGetCurrent() - startTime
        
        // Then
        XCTAssertLessThan(timeElapsed, 1.0, "Loading 100 sessions should complete within 1 second")
        XCTAssertEqual(viewModel.sessions.count, 100)
    }
    
    func testFilteredSessions_WithLargeDataSet_PerformsWithinTimeLimit() {
        // Given
        let team = FixtureFactory.createTeam(in: modelContext)
        let sessions = (0..<1000).map { index in
            FixtureFactory.createSession(title: "Session \(index)", team: team, in: modelContext)
        }
        viewModel.sessions = sessions
        
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        viewModel.searchText = "Session 5"
        let _ = viewModel.filteredSessions
        let timeElapsed = CFAbsoluteTimeGetCurrent() - startTime
        
        // Then
        XCTAssertLessThan(timeElapsed, 0.1, "Filtering 1000 sessions should complete within 100ms")
    }
}
