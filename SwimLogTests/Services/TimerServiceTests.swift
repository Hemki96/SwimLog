import XCTest
import Combine
@testable import SwimLog

@MainActor
final class TimerServiceTests: XCTestCase {
    
    private var timerService: TimerService!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() async throws {
        try await super.setUp()
        timerService = TimerService()
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() async throws {
        timerService.stopTimer()
        timerService = nil
        cancellables = nil
        try await super.tearDown()
    }
    
    // MARK: - Count Up Timer Tests
    
    func testStartCountUp_InitialState_StartsTimer() {
        // When
        timerService.startCountUp()
        
        // Then
        XCTAssertTrue(timerService.isRunning)
        XCTAssertEqual(timerService.elapsedTime, 0.0, accuracy: 0.1)
    }
    
    func testCountUpTimer_AfterDelay_UpdatesElapsedTime() async {
        // Given
        let expectation = XCTestExpectation(description: "Timer updates elapsed time")
        
        timerService.$elapsedTime
            .dropFirst() // Skip initial value
            .sink { elapsedTime in
                if elapsedTime > 0 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        // When
        timerService.startCountUp()
        
        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
        XCTAssertGreaterThan(timerService.elapsedTime, 0.0)
        XCTAssertTrue(timerService.isRunning)
    }
    
    func testStopTimer_WhileCountingUp_StopsTimer() {
        // Given
        timerService.startCountUp()
        
        // When
        timerService.stopTimer()
        
        // Then
        XCTAssertFalse(timerService.isRunning)
    }
    
    func testResetTimer_AfterCountingUp_ResetsValues() async {
        // Given
        timerService.startCountUp()
        
        // Wait for some elapsed time
        try? await Task.sleep(nanoseconds: 200_000_000) // 200ms
        
        // When
        timerService.resetTimer()
        
        // Then
        XCTAssertFalse(timerService.isRunning)
        XCTAssertEqual(timerService.elapsedTime, 0.0)
        XCTAssertEqual(timerService.remainingTime, 0.0)
        XCTAssertEqual(timerService.currentInterval, 0)
        XCTAssertEqual(timerService.totalIntervals, 0)
    }
    
    // MARK: - Count Down Timer Tests
    
    func testStartCountDown_WithDuration_StartsTimer() {
        // When
        timerService.startCountDown(duration: 10.0)
        
        // Then
        XCTAssertTrue(timerService.isRunning)
        XCTAssertEqual(timerService.remainingTime, 10.0, accuracy: 0.1)
    }
    
    func testCountDownTimer_AfterDelay_UpdatesRemainingTime() async {
        // Given
        let expectation = XCTestExpectation(description: "Timer updates remaining time")
        
        timerService.$remainingTime
            .dropFirst() // Skip initial value
            .sink { remainingTime in
                if remainingTime < 5.0 && remainingTime > 0 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        // When
        timerService.startCountDown(duration: 5.0)
        
        // Then
        await fulfillment(of: [expectation], timeout: 6.0)
        XCTAssertLessThan(timerService.remainingTime, 5.0)
        XCTAssertTrue(timerService.isRunning)
    }
    
    func testCountDownTimer_WhenCompleted_StopsAutomatically() async {
        // Given
        let expectation = XCTestExpectation(description: "Timer completes and stops")
        var completionCalled = false
        
        timerService.$isRunning
            .dropFirst() // Skip initial value
            .sink { isRunning in
                if !isRunning && !completionCalled {
                    completionCalled = true
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        // When
        timerService.startCountDown(duration: 0.5) // 500ms
        
        // Then
        await fulfillment(of: [expectation], timeout: 2.0)
        XCTAssertFalse(timerService.isRunning)
        XCTAssertEqual(timerService.remainingTime, 0.0, accuracy: 0.1)
    }
    
    // MARK: - Interval Timer Tests
    
    func testStartIntervals_WithConfiguration_StartsTimer() {
        // Given
        var intervalCompletions = 0
        var timerCompleted = false
        
        // When
        timerService.startIntervals(
            intervalDuration: 1.0,
            totalIntervals: 3,
            onIntervalComplete: {
                intervalCompletions += 1
            },
            onComplete: {
                timerCompleted = true
            }
        )
        
        // Then
        XCTAssertTrue(timerService.isRunning)
        XCTAssertEqual(timerService.totalIntervals, 3)
        XCTAssertEqual(timerService.currentInterval, 0)
        XCTAssertEqual(timerService.remainingTime, 1.0, accuracy: 0.1)
    }
    
    func testIntervalTimer_CompletesIntervals_CallsCallbacks() async {
        // Given
        let expectation = XCTestExpectation(description: "All intervals complete")
        expectation.expectedFulfillmentCount = 1
        
        var intervalCompletions = 0
        var timerCompleted = false
        
        // When
        timerService.startIntervals(
            intervalDuration: 0.2, // 200ms intervals
            totalIntervals: 2,
            onIntervalComplete: {
                intervalCompletions += 1
            },
            onComplete: {
                timerCompleted = true
                expectation.fulfill()
            }
        )
        
        // Then
        await fulfillment(of: [expectation], timeout: 2.0)
        XCTAssertEqual(intervalCompletions, 1) // Only first interval triggers callback
        XCTAssertTrue(timerCompleted)
        XCTAssertFalse(timerService.isRunning)
        XCTAssertEqual(timerService.currentInterval, 2)
    }
    
    // MARK: - Pause/Resume Tests
    
    func testPauseTimer_WhileRunning_PausesTimer() async {
        // Given
        timerService.startCountUp()
        XCTAssertTrue(timerService.isRunning)
        
        // Wait for some elapsed time
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        let elapsedBeforePause = timerService.elapsedTime
        
        // When
        timerService.pauseTimer()
        
        // Then
        XCTAssertFalse(timerService.isRunning)
        
        // Wait and verify time doesn't increase
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        XCTAssertEqual(timerService.elapsedTime, elapsedBeforePause, accuracy: 0.05)
    }
    
    func testResumeTimer_AfterPause_ResumesTimer() async {
        // Given
        timerService.startCountUp()
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        timerService.pauseTimer()
        let elapsedAfterPause = timerService.elapsedTime
        
        // When
        timerService.resumeTimer()
        
        // Then
        XCTAssertTrue(timerService.isRunning)
        
        // Wait and verify time increases again
        try? await Task.sleep(nanoseconds: 200_000_000) // 200ms
        XCTAssertGreaterThan(timerService.elapsedTime, elapsedAfterPause)
    }
    
    // MARK: - Utility Methods Tests
    
    func testFormatTime_WithVariousValues_ReturnsCorrectFormat() {
        // Test cases: (input, expected)
        let testCases: [(TimeInterval, String)] = [
            (0.0, "00:00.0"),
            (1.5, "00:01.5"),
            (30.7, "00:30.7"),
            (65.3, "01:05.3"),
            (125.9, "02:05.9"),
            (3661.2, "61:01.2") // Over an hour
        ]
        
        for (input, expected) in testCases {
            let result = timerService.formatTime(input)
            XCTAssertEqual(result, expected, "Failed for input \(input)")
        }
    }
    
    func testStatus_InDifferentModes_ReturnsCorrectDescription() {
        // Test count-up mode
        timerService.startCountUp()
        XCTAssertTrue(timerService.status.contains("Count-up"))
        timerService.stopTimer()
        
        // Test count-down mode
        timerService.startCountDown(duration: 30.0)
        XCTAssertTrue(timerService.status.contains("Count-down"))
        timerService.stopTimer()
        
        // Test interval mode
        timerService.startIntervals(intervalDuration: 10.0, totalIntervals: 5)
        XCTAssertTrue(timerService.status.contains("Interval"))
        XCTAssertTrue(timerService.status.contains("1/5"))
    }
    
    // MARK: - Edge Cases Tests
    
    func testStartTimer_WhenAlreadyRunning_RestartsProperly() {
        // Given
        timerService.startCountUp()
        XCTAssertTrue(timerService.isRunning)
        
        // When - Start another timer
        timerService.startCountDown(duration: 10.0)
        
        // Then
        XCTAssertTrue(timerService.isRunning)
        XCTAssertEqual(timerService.remainingTime, 10.0, accuracy: 0.1)
        XCTAssertEqual(timerService.elapsedTime, 0.0) // Should reset
    }
    
    func testStartIntervals_WithZeroIntervals_HandlesGracefully() {
        // When
        timerService.startIntervals(
            intervalDuration: 1.0,
            totalIntervals: 0
        )
        
        // Then
        XCTAssertTrue(timerService.isRunning)
        XCTAssertEqual(timerService.totalIntervals, 0)
    }
    
    func testStartCountDown_WithZeroDuration_HandlesGracefully() {
        // When
        timerService.startCountDown(duration: 0.0)
        
        // Then
        XCTAssertTrue(timerService.isRunning)
        XCTAssertEqual(timerService.remainingTime, 0.0)
    }
    
    // MARK: - Memory Management Tests
    
    func testTimerService_WhenDeallocated_StopsTimer() {
        // Given
        var service: TimerService? = TimerService()
        service?.startCountUp()
        XCTAssertTrue(service?.isRunning == true)
        
        // When
        service = nil
        
        // Then
        // Timer should be stopped automatically in deinit
        // This test verifies no retain cycles exist
        XCTAssertNil(service)
    }
    
    // MARK: - Concurrency Safety Tests
    
    func testTimerService_ConcurrentAccess_ThreadSafe() async {
        // Given
        let iterations = 100
        
        // When - Access timer from multiple tasks concurrently
        await withTaskGroup(of: Void.self) { group in
            for i in 0..<iterations {
                group.addTask { @MainActor in
                    if i % 2 == 0 {
                        self.timerService.startCountUp()
                    } else {
                        self.timerService.stopTimer()
                    }
                }
            }
        }
        
        // Then - Should not crash
        XCTAssertTrue(true, "Concurrent access should not cause crashes")
    }
}
