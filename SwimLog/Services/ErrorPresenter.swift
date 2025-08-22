import SwiftUI
import Foundation

/// Centralized error presenter for consistent error handling across the app
/// Provides standardized alerts, toasts, and error presentation
@MainActor
final class ErrorPresenter: ObservableObject {
    static let shared = ErrorPresenter()
    
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var errorTitle = "Fehler"
    @Published var showToast = false
    @Published var toastMessage = ""
    @Published var toastType: ToastType = .error
    
    private init() {}
    
    // MARK: - Error Presentation Methods
    
    /// Present a standard error alert
    func presentError(
        title: String = "Fehler",
        message: String,
        error: Error? = nil
    ) {
        errorTitle = title
        errorMessage = error != nil ? "\(message)\n\nDetails: \(error!.localizedDescription)" : message
        showError = true
        
        logError("Error presented: \(message)", error: error)
    }
    
    /// Present a toast notification
    func presentToast(
        message: String,
        type: ToastType = .info,
        duration: TimeInterval = 3.0
    ) {
        toastMessage = message
        toastType = type
        showToast = true
        
        // Auto-dismiss toast
        Task {
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            await MainActor.run {
                showToast = false
            }
        }
        
        logInfo("Toast presented: \(message)")
    }
    
    /// Present a success message
    func presentSuccess(_ message: String) {
        presentToast(message: message, type: .success)
    }
    
    /// Present a warning message
    func presentWarning(_ message: String) {
        presentToast(message: message, type: .warning)
    }
    
    /// Present an info message
    func presentInfo(_ message: String) {
        presentToast(message: message, type: .info)
    }
    
    /// Dismiss current error
    func dismissError() {
        showError = false
        errorMessage = ""
        errorTitle = "Fehler"
    }
    
    /// Dismiss current toast
    func dismissToast() {
        showToast = false
        toastMessage = ""
    }
    
    // MARK: - Convenience Methods
    
    /// Present data fetch error
    func presentDataFetchError(_ error: Error, context: String) {
        presentError(
            title: "Datenfehler",
            message: "Fehler beim Laden der Daten aus \(context)",
            error: error
        )
    }
    
    /// Present save error
    func presentSaveError(_ error: Error, context: String) {
        presentError(
            title: "Speicherfehler",
            message: "Fehler beim Speichern der Daten in \(context)",
            error: error
        )
    }
    
    /// Present network error
    func presentNetworkError(_ error: Error) {
        presentError(
            title: "Netzwerkfehler",
            message: "Verbindungsproblem aufgetreten",
            error: error
        )
    }
    
    /// Present validation error
    func presentValidationError(_ message: String) {
        presentError(
            title: "Validierungsfehler",
            message: message
        )
    }
}

// MARK: - Toast Types

enum ToastType {
    case success
    case error
    case warning
    case info
    
    var color: Color {
        switch self {
        case .success: return .green
        case .error: return .red
        case .warning: return .orange
        case .info: return .blue
        }
    }
    
    var icon: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error: return "xmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .info: return "info.circle.fill"
        }
    }
}

// MARK: - Error Presenter View Modifier

struct ErrorPresenterModifier: ViewModifier {
    @StateObject private var errorPresenter = ErrorPresenter.shared
    
    func body(content: Content) -> some View {
        content
            .alert(errorPresenter.errorTitle, isPresented: $errorPresenter.showError) {
                Button("OK") {
                    errorPresenter.dismissError()
                }
            } message: {
                Text(errorPresenter.errorMessage)
            }
            .overlay(
                ToastView(
                    message: errorPresenter.toastMessage,
                    type: errorPresenter.toastType,
                    isShowing: $errorPresenter.showToast
                )
            )
    }
}

// MARK: - Toast View

@MainActor
struct ToastView: View {
    let message: String
    let type: ToastType
    @Binding var isShowing: Bool
    
    var body: some View {
        if isShowing && !message.isEmpty {
            VStack {
                HStack(spacing: 12) {
                    Image(systemName: type.icon)
                        .foregroundColor(type.color)
                    
                    Text(message)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Button {
                        isShowing = false
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                Spacer()
            }
            .transition(.move(edge: .top).combined(with: .opacity))
            .animation(.easeInOut(duration: 0.3), value: isShowing)
        }
    }
}

// MARK: - View Extension

extension View {
    /// Add error presenter to any view
    func withErrorPresenter() -> some View {
        modifier(ErrorPresenterModifier())
    }
}
