import SwiftUI
import SwiftData

/// Detailed view for a single project
struct ProjectDetailView: View {
    let project: Project
    
    var body: some View {
        ScrollView {
            VStack(spacing: BonfireSpacing.lg) {
                // Header card
                headerCard
                
                // Quick actions
                if project.status == .completed {
                    quickActions
                }
                
                // Components section
                if !project.components.isEmpty {
                    componentsSection
                }
                
                // Builds section
                if !project.builds.isEmpty {
                    buildsSection
                }
                
                // Description
                descriptionSection
            }
            .padding()
        }
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var headerCard: some View {
        VStack(spacing: BonfireSpacing.md) {
            // Status badge
            HStack {
                Circle()
                    .fill(project.statusColor)
                    .frame(width: 8, height: 8)
                Text(project.status.rawValue.capitalized)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(project.statusColor.opacity(0.15))
            .clipShape(Capsule())
            
            // Bundle ID
            Text(project.bundleId)
                .font(.subheadline)
                .foregroundStyle(BonfireColors.textSecondary)
            
            // Style and date
            HStack(spacing: BonfireSpacing.lg) {
                Label(project.style.displayName, systemImage: "paintbrush")
                Label(project.formattedDate, systemImage: "calendar")
            }
            .font(.caption)
            .foregroundStyle(BonfireColors.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(BonfireSpacing.lg)
        .background(BonfireColors.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.lg))
    }
    
    private var quickActions: some View {
        HStack(spacing: BonfireSpacing.md) {
            if let url = project.testFlightURL {
                Link(destination: URL(string: url)!) {
                    Label("TestFlight", systemImage: "paperplane.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(BonfireColors.accent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.md))
                }
            }
            
            Button {
                // Rebuild action
            } label: {
                Label("Rebuild", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(BonfireColors.backgroundSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.md))
            }
        }
    }
    
    private var componentsSection: some View {
        VStack(alignment: .leading, spacing: BonfireSpacing.sm) {
            Text("Generated Components")
                .font(.headline)
            
            ForEach(project.components) { component in
                HStack {
                    Image(systemName: iconForType(component.componentType))
                        .foregroundStyle(BonfireColors.accent)
                    
                    VStack(alignment: .leading) {
                        Text(component.name)
                            .font(.subheadline)
                        Text(component.filename)
                            .font(.caption)
                            .foregroundStyle(BonfireColors.textMuted)
                    }
                    
                    Spacer()
                }
                .padding(BonfireSpacing.md)
                .background(BonfireColors.backgroundSecondary)
                .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.sm))
            }
        }
    }
    
    private var buildsSection: some View {
        VStack(alignment: .leading, spacing: BonfireSpacing.sm) {
            Text("Build History")
                .font(.headline)
            
            ForEach(project.builds) { build in
                HStack {
                    Circle()
                        .fill(build.statusColor)
                        .frame(width: 8, height: 8)
                    
                    VStack(alignment: .leading) {
                        Text("Build #\(build.buildNumber)")
                            .font(.subheadline)
                        Text(build.startedAt.formatted())
                            .font(.caption)
                            .foregroundStyle(BonfireColors.textMuted)
                    }
                    
                    Spacer()
                    
                    if let duration = build.formattedDuration {
                        Text(duration)
                            .font(.caption)
                            .foregroundStyle(BonfireColors.textSecondary)
                    }
                }
                .padding(BonfireSpacing.md)
                .background(BonfireColors.backgroundSecondary)
                .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.sm))
            }
        }
    }
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: BonfireSpacing.sm) {
            Text("Description")
                .font(.headline)
            
            Text(project.appDescription)
                .font(.subheadline)
                .foregroundStyle(BonfireColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(BonfireSpacing.md)
        .background(BonfireColors.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.md))
    }
    
    private func iconForType(_ type: ComponentType) -> String {
        switch type {
        case .view: return "rectangle.on.rectangle"
        case .model: return "cube"
        case .viewModel: return "gearshape.2"
        case .service: return "server.rack"
        }
    }
}

#Preview {
    NavigationStack {
        ProjectDetailView(project: Project(
            name: "MeditationApp",
            bundleId: "com.example.meditation",
            appDescription: "A calming meditation app with daily sessions",
            style: .modern
        ))
    }
}
