import SwiftUI
import SwiftData

/// Displays list of all generated projects
struct ProjectsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Project.createdAt, order: .reverse) private var projects: [Project]
    
    var body: some View {
        NavigationStack {
            Group {
                if projects.isEmpty {
                    EmptyStateView(
                        icon: "folder",
                        title: "No Projects Yet",
                        message: "Create your first SwiftUI app to see it here"
                    )
                } else {
                    List {
                        ForEach(projects) { project in
                            NavigationLink(value: project) {
                                ProjectRowView(project: project)
                            }
                        }
                        .onDelete(perform: deleteProjects)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Projects")
            .navigationDestination(for: Project.self) { project in
                ProjectDetailView(project: project)
            }
        }
    }
    
    private func deleteProjects(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(projects[index])
        }
    }
}

struct ProjectRowView: View {
    let project: Project
    
    var body: some View {
        HStack(spacing: BonfireSpacing.md) {
            // Status indicator
            Circle()
                .fill(project.statusColor)
                .frame(width: 10, height: 10)
            
            // Project info
            VStack(alignment: .leading, spacing: BonfireSpacing.xs) {
                Text(project.name)
                    .font(.headline)
                
                Text(project.bundleId)
                    .font(.caption)
                    .foregroundStyle(BonfireColors.textSecondary)
            }
            
            Spacer()
            
            // Date and style
            VStack(alignment: .trailing, spacing: BonfireSpacing.xs) {
                Text(project.formattedDate)
                    .font(.caption)
                    .foregroundStyle(BonfireColors.textMuted)
                
                Text(project.style.displayName)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(BonfireColors.backgroundSecondary)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, BonfireSpacing.xs)
    }
}

#Preview {
    ProjectsListView()
        .modelContainer(for: [Project.self], inMemory: true)
}
