import Foundation
import os.log

/// Centralized logging service for SwimLog Pro
/// Replaces all print() statements with proper logging levels
final class LogService: ObservableObject {
    static let shared = LogService()
    
    private let logger = Logger(subsystem: "com.swimlog.pro", category: "app")
    
    private init() {}
    
    // MARK: - Logging Methods
    
    func debug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        #if DEBUG
        logger.debug("[\(self.sourceFileName(filePath: file)):\(line)] \(function): \(message)")
        #endif
    }
    
    func info(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        logger.info("[\(self.sourceFileName(filePath: file)):\(line)] \(function): \(message)")
    }
    
    func warning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        logger.warning("[\(self.sourceFileName(filePath: file)):\(line)] \(function): \(message)")
    }
    
    func error(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
        if let error = error {
            logger.error("[\(self.sourceFileName(filePath: file)):\(line)] \(function): \(message) - Error: \(error.localizedDescription)")
        } else {
            logger.error("[\(self.sourceFileName(filePath: file)):\(line)] \(function): \(message)")
        }
    }
    
    func fault(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
        if let error = error {
            logger.fault("[\(self.sourceFileName(filePath: file)):\(line)] \(function): \(message) - Error: \(error.localizedDescription)")
        } else {
            logger.fault("[\(self.sourceFileName(filePath: file)):\(line)] \(function): \(message)")
        }
    }
    
    // MARK: - Convenience Methods
    
    func sessionCreated(_ session: Session) {
        info("Session created: \(session.title) (\(session.id))")
    }
    
    func sessionDeleted(_ session: Session) {
        info("Session deleted: \(session.title) (\(session.id))")
    }
    
    func athleteCreated(_ athlete: Athlete) {
        info("Athlete created: \(athlete.name) (\(athlete.id))")
    }
    
    func teamCreated(_ team: Team) {
        info("Team created: \(team.name) (\(team.id))")
    }
    
    func dataFetchError(_ error: Error, context: String) {
        self.error("Data fetch failed in \(context)", error: error)
    }
    
    func saveError(_ error: Error, context: String) {
        self.error("Data save failed in \(context)", error: error)
    }
    
    // MARK: - Private Helpers
    
    private func sourceFileName(filePath: String) -> String {
        let components = filePath.components(separatedBy: "/")
        return components.isEmpty ? "" : components.last ?? ""
    }
}

// MARK: - Global Logging Functions

/// Global logging functions for easy access
@MainActor
func logDebug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
    LogService.shared.debug(message, file: file, function: function, line: line)
}

@MainActor
func logInfo(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
    LogService.shared.info(message, file: file, function: function, line: line)
}

@MainActor
func logWarning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
    LogService.shared.warning(message, file: file, function: function, line: line)
}

@MainActor
func logError(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
    LogService.shared.error(message, error: error, file: file, function: function, line: line)
}

@MainActor
func logFault(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
    LogService.shared.fault(message, error: error, file: file, function: function, line: line)
}
