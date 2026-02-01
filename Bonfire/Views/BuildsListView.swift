import SwiftUI
import SwiftData

/// Displays all builds across projects
struct BuildsListView: View {
    @Query(sort: \Build.startedAt, order: .reverse) private var builds: [Build]
    
    var body: some View {
        NavigationStack {
            Group {
                if builds.isEmpty {
                    EmptyStateView(
                        icon: "hammer",
                        title: "No Builds Yet",
                        message: "Builds will appear here after you create an app"
                    )
                } else {
                    List(builds) { build in
                        BuildRowView(build: build)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Builds")
        }
    }
}

struct BuildRowView: View {
    let build: Build
    
    var body: some View {
        HStack(spacing: BonfireSpacing.md) {
            // Status indicator
            ZStack {
                Circle()
                    .fill(build.statusColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: iconForStatus(build.status))
                    .foregroundStyle(build.statusColor)
            }
            
            // Build info
            VStack(alignment: .leading, spacing: BonfireSpacing.xs) {
                HStack {
                    Text("Build #\(build.buildNumber)")
                        .font(.headline)
                    
                    if build.status == .inProgress {
                        ProgressView()
                            .scaleEffect(0.7)
                    }
                }
                
                if let projectName = build.project?.name {
                    Text(projectName)
                        .font(.subheadline)
                        .foregroundStyle(BonfireColors.textSecondary)
                }
                
                Text(build.startedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(BonfireColors.textMuted)
            }
            
            Spacer()
            
            // Duration or status
            VStack(alignment: .trailing, spacing: BonfireSpacing.xs) {
                Text(build.status.rawValue.capitalized)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(build.statusColor)
                
                if let duration = build.formattedDuration {
                    Text(duration)
                        .font(.caption)
                        .foregroundStyle(BonfireColors.textMuted)
                }
            }
        }
        .padding(.vertical, BonfireSpacing.xs)
    }
    
    private func iconForStatus(_ status: BuildStatus) -> String {
        switch status {
        case .queued: return "clock"
        case .inProgress: return "hammer"
        case .completed: return "checkmark.circle.fill"
        case .failed: return "xmark.circle.fill"
        }
    }
}

#Preview {
    BuildsListView()
        .modelContainer(for: [Build.self], inMemory: true)
}
