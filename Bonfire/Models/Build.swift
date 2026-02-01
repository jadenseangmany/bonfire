import Foundation
import SwiftData

/// Build status for tracking CI/CD progress
enum BuildStatus: String, Codable {
    case queued
    case inProgress
    case completed
    case failed
}

/// A build record for an iOS app
@Model
final class Build {
    var id: UUID
    var buildNumber: String
    var version: String
    var status: BuildStatus
    var configuration: String
    var startedAt: Date
    var completedAt: Date?
    
    /// TestFlight URL if uploaded
    var testFlightURL: String?
    
    /// Build logs
    var logs: [String]
    
    /// Error message if failed
    var errorMessage: String?
    
    /// Parent project
    var project: Project?
    
    init(
        buildNumber: String,
        version: String = "1.0.0",
        configuration: String = "Release"
    ) {
        self.id = UUID()
        self.buildNumber = buildNumber
        self.version = version
        self.status = .queued
        self.configuration = configuration
        self.startedAt = Date()
        self.logs = []
    }
    
    /// Duration of the build
    var duration: TimeInterval? {
        guard let completedAt else { return nil }
        return completedAt.timeIntervalSince(startedAt)
    }
    
    /// Formatted duration string
    var formattedDuration: String? {
        guard let duration else { return nil }
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return "\(minutes)m \(seconds)s"
    }
    
    /// Status display color
    var statusColor: SwiftUI.Color {
        switch status {
        case .queued: return .gray
        case .inProgress: return .orange
        case .completed: return .green
        case .failed: return .red
        }
    }
}
