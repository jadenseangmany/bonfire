import SwiftUI

/// Displays workflow progress during app creation
struct WorkflowProgressView: View {
    let currentStage: WorkflowStage
    let completedStages: Set<WorkflowStage>
    let statusMessage: String
    let progress: Double
    
    private let activeStages: [WorkflowStage] = [
        .planning, .generating, .validating, .building, .deploying
    ]
    
    var body: some View {
        VStack(spacing: BonfireSpacing.lg) {
            // Progress bar
            progressBar
            
            // Stage indicators
            stageIndicators
            
            // Status message
            statusSection
        }
        .padding(BonfireSpacing.lg)
        .background(BonfireColors.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.lg))
    }
    
    private var progressBar: some View {
        VStack(alignment: .leading, spacing: BonfireSpacing.sm) {
            HStack {
                Text("Building Your App")
                    .font(.headline)
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.subheadline)
                    .foregroundStyle(BonfireColors.textSecondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(BonfireColors.backgroundTertiary)
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(BonfireColors.accentGradient)
                        .frame(width: geometry.size.width * progress, height: 8)
                        .animation(.easeInOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: 8)
        }
    }
    
    private var stageIndicators: some View {
        HStack(spacing: 0) {
            ForEach(Array(activeStages.enumerated()), id: \.element) { index, stage in
                StageIndicator(
                    stage: stage,
                    currentStage: currentStage,
                    completedStages: completedStages
                )
                
                if index < activeStages.count - 1 {
                    Spacer()
                }
            }
        }
    }
    
    private var statusSection: some View {
        HStack {
            if currentStage != .completed && currentStage != .failed {
                ProgressView()
                    .scaleEffect(0.8)
            }
            
            Text(statusMessage)
                .font(.subheadline)
                .foregroundStyle(BonfireColors.textSecondary)
            
            Spacer()
        }
        .padding(BonfireSpacing.md)
        .background(BonfireColors.backgroundTertiary)
        .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.sm))
    }
}

#Preview {
    VStack(spacing: 20) {
        WorkflowProgressView(
            currentStage: .generating,
            completedStages: [.planning],
            statusMessage: "Generating SwiftUI components...",
            progress: 0.35
        )
        
        WorkflowProgressView(
            currentStage: .building,
            completedStages: [.planning, .generating, .validating],
            statusMessage: "Building Xcode project...",
            progress: 0.75
        )
    }
    .padding()
}
