import SwiftUI
import SwiftData

/// Main entry point for the Bonfire iOS app
@main
struct BonfireApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            Project.self,
            GeneratedComponent.self,
            Build.self
        ])
    }
}
