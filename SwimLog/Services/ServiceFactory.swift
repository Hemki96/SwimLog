import Foundation
import SwiftData
import SwiftUI

/// Service factory for dependency injection and service management
/// Provides centralized creation and configuration of all app services
@MainActor
final class ServiceFactory: ObservableObject {
    static let shared = ServiceFactory()
    
    // MARK: - Service Instances
    
    private(set) lazy var logService = LogService.shared
    private(set) lazy var errorPresenter = ErrorPresenter.shared
    private(set) lazy var timerService = TimerService()
    
    // MARK: - Service Dependencies
    
    private var modelContext: ModelContext?
    
    private init() {
        logInfo("ServiceFactory initialized")
    }
    
    // MARK: - Configuration
    
    /// Configure the service factory with required dependencies
    func configure(modelContext: ModelContext) {
        self.modelContext = modelContext
        logInfo("ServiceFactory configured with ModelContext")
    }
    
    // MARK: - Service Creation
    
    /// Create a new timer service instance
    func createTimerService() -> TimerService {
        let timer = TimerService()
        logInfo("New TimerService instance created")
        return timer
    }
    
    /// Create a new analytics service instance
    func createAnalyticsService() -> AnalyticsService {
        guard let modelContext = modelContext else {
            logError("ModelContext not available for AnalyticsService creation")
            fatalError("ServiceFactory not properly configured")
        }
        
        let analytics = AnalyticsService(modelContext: modelContext)
        logInfo("New AnalyticsService instance created")
        return analytics
    }
    
    /// Create a new export service instance
    func createExportService() -> ExportService {
        guard let modelContext = modelContext else {
            logError("ModelContext not available for ExportService creation")
            fatalError("ServiceFactory not properly configured")
        }
        
        let analytics = createAnalyticsService()
        let export = ExportService(analyticsService: analytics)
        logInfo("New ExportService instance created")
        return export
    }
    
    /// Create a new seed service instance
    func createSeedService() -> SeedService {
        guard let modelContext = modelContext else {
            logError("ModelContext not available for SeedService creation")
            fatalError("ServiceFactory not properly configured")
        }
        
        let seed = SeedService(modelContext: modelContext)
        logInfo("New SeedService instance created")
        return seed
    }
    
    // MARK: - ViewModel Creation
    
    /// Create a new sessions view model
    func createSessionsViewModel() -> SessionsViewModel {
        guard let modelContext = modelContext else {
            logError("ModelContext not available for SessionsViewModel creation")
            fatalError("ServiceFactory not properly configured")
        }
        
        let viewModel = SessionsViewModel(modelContext: modelContext)
        logInfo("New SessionsViewModel instance created")
        return viewModel
    }
    
    // MARK: - Service Validation
    
    /// Validate that all required services are properly configured
    func validateConfiguration() -> Bool {
        guard modelContext != nil else {
            logError("ServiceFactory validation failed: ModelContext not configured")
            return false
        }
        
        logInfo("ServiceFactory validation successful")
        return true
    }
    
    // MARK: - Service Cleanup
    
    /// Clean up all service instances
    func cleanup() {
        timerService.stopTimer()
        logInfo("ServiceFactory cleanup completed")
    }
}

// MARK: - Service Environment

struct ServiceFactoryKey: EnvironmentKey {
    static let defaultValue: ServiceFactory = ServiceFactory.shared
}

extension EnvironmentValues {
    var serviceFactory: ServiceFactory {
        get { self[ServiceFactoryKey.self] }
        set { self[ServiceFactoryKey.self] = newValue }
    }
}
