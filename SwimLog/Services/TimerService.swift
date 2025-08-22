import Foundation
import Combine

/// Safe timer service with proper lifecycle management and concurrency safety
/// Handles count-up, count-down, and interval timers with automatic cleanup
@MainActor
final class TimerService: ObservableObject {
    // MARK: - Published Properties
    
    @Published var isRunning = false
    @Published var elapsedTime: TimeInterval = 0
    @Published var remainingTime: TimeInterval = 0
    @Published var currentInterval = 0
    @Published var totalIntervals = 0
    
    // MARK: - Private Properties
    
    private var timer: Timer?
    private var mode: TimerMode = .countUp
    private var intervalDuration: TimeInterval = 0
    private var onIntervalComplete: (() -> Void)?
    private var onComplete: (() -> Void)?
    
    // MARK: - Timer Modes
    
    enum TimerMode {
        case countUp
        case countDown
        case intervals
    }
    
    // MARK: - Initialization
    
    init() {
        logInfo("TimerService initialized")
    }
    
    deinit {
        Task { @MainActor in
            stopTimer()
            logInfo("TimerService deallocated")
        }
    }
    
    // MARK: - Public Methods
    
    /// Start a count-up timer
    func startCountUp() {
        mode = .countUp
        elapsedTime = 0
        startTimer()
        logInfo("Count-up timer started")
    }
    
    /// Start a count-down timer
    func startCountDown(duration: TimeInterval) {
        mode = .countDown
        remainingTime = duration
        startTimer()
        logInfo("Count-down timer started for \(duration) seconds")
    }
    
    /// Start an interval timer
    func startIntervals(
        intervalDuration: TimeInterval,
        totalIntervals: Int,
        onIntervalComplete: (() -> Void)? = nil,
        onComplete: (() -> Void)? = nil
    ) {
        mode = .intervals
        self.intervalDuration = intervalDuration
        self.totalIntervals = totalIntervals
        self.currentInterval = 0
        self.onIntervalComplete = onIntervalComplete
        self.onComplete = onComplete
        self.remainingTime = intervalDuration
        
        startTimer()
        logInfo("Interval timer started: \(totalIntervals) intervals of \(intervalDuration) seconds each")
    }
    
    /// Stop the current timer
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        
        logInfo("Timer stopped")
    }
    
    /// Reset the timer to initial state
    func resetTimer() {
        stopTimer()
        elapsedTime = 0
        remainingTime = 0
        currentInterval = 0
        totalIntervals = 0
        
        logInfo("Timer reset")
    }
    
    /// Pause the current timer
    func pauseTimer() {
        guard isRunning else { return }
        
        timer?.invalidate()
        timer = nil
        isRunning = false
        
        logInfo("Timer paused")
    }
    
    /// Resume the current timer
    func resumeTimer() {
        guard !isRunning else { return }
        
        startTimer()
        logInfo("Timer resumed")
    }
    
    // MARK: - Private Methods
    
    private func startTimer() {
        stopTimer() // Ensure any existing timer is cleaned up
        
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateTimer()
            }
        }
        
        // Ensure timer runs even when scrolling
        RunLoop.current.add(timer!, forMode: .common)
    }
    
    private func updateTimer() {
        switch mode {
        case .countUp:
            elapsedTime += 0.1
            
        case .countDown:
            remainingTime = max(0, remainingTime - 0.1)
            if remainingTime <= 0 {
                stopTimer()
                onComplete?()
                logInfo("Count-down timer completed")
            }
            
        case .intervals:
            remainingTime = max(0, remainingTime - 0.1)
            if remainingTime <= 0 {
                currentInterval += 1
                
                if currentInterval >= totalIntervals {
                    stopTimer()
                    onComplete?()
                    logInfo("Interval timer completed: \(totalIntervals) intervals")
                } else {
                    remainingTime = intervalDuration
                    onIntervalComplete?()
                    logInfo("Interval \(currentInterval) completed")
                }
            }
        }
    }
    
    // MARK: - Utility Methods
    
    /// Format time as MM:SS.mm
    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let tenths = Int((time.truncatingRemainder(dividingBy: 1)) * 10)
        
        return String(format: "%02d:%02d.%01d", minutes, seconds, tenths)
    }
    
    /// Get current timer status
    var status: String {
        switch mode {
        case .countUp:
            return "Count-up: \(formatTime(elapsedTime))"
        case .countDown:
            return "Count-down: \(formatTime(remainingTime))"
        case .intervals:
            return "Interval \(currentInterval + 1)/\(totalIntervals): \(formatTime(remainingTime))"
        }
    }
}

// MARK: - Timer Service Factory

@MainActor
final class TimerServiceFactory {
    static func createTimerService() -> TimerService {
        return TimerService()
    }
}
