import SwiftUI

/// Root view with tab navigation
struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            CreateProjectView()
                .tabItem {
                    Label("Create", systemImage: "sparkles")
                }
                .tag(0)
            
            ProjectsListView()
                .tabItem {
                    Label("Projects", systemImage: "folder")
                }
                .tag(1)
            
            BuildsListView()
                .tabItem {
                    Label("Builds", systemImage: "hammer")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(3)
        }
        .tint(BonfireColors.accent)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Project.self], inMemory: true)
}
