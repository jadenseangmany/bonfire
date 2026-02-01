import SwiftUI

/// Reusable UI components for Bonfire
struct BonfireTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: BonfireSpacing.sm) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(BonfireColors.textSecondary)
            
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .padding(BonfireSpacing.md)
                .background(BonfireColors.backgroundSecondary)
                .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.md))
        }
    }
}

struct BonfireTextEditor: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var minHeight: CGFloat = 120
    
    var body: some View {
        VStack(alignment: .leading, spacing: BonfireSpacing.sm) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(BonfireColors.textSecondary)
            
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundStyle(BonfireColors.textMuted)
                        .padding(BonfireSpacing.md)
                }
                
                TextEditor(text: $text)
                    .scrollContentBackground(.hidden)
                    .padding(BonfireSpacing.sm)
            }
            .frame(minHeight: minHeight)
            .background(BonfireColors.backgroundSecondary)
            .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.md))
        }
    }
}

struct PrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    var isLoading: Bool = false
    var isDisabled: Bool = false
    
    init(_ title: String, icon: String? = nil, isLoading: Bool = false, isDisabled: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: BonfireSpacing.sm) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, BonfireSpacing.md)
            .background(BonfireColors.accentGradient)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.md))
            .shadow(color: .orange.opacity(0.3), radius: 8, y: 4)
        }
        .disabled(isLoading || isDisabled)
        .opacity(isDisabled ? 0.6 : 1)
    }
}

struct SecondaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    
    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: BonfireSpacing.sm) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, BonfireSpacing.md)
            .background(BonfireColors.backgroundSecondary)
            .foregroundStyle(BonfireColors.textPrimary)
            .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.md))
        }
    }
}

struct StyleOptionCard: View {
    let style: DesignStyle
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: BonfireSpacing.sm) {
                RoundedRectangle(cornerRadius: BonfireRadius.sm)
                    .fill(LinearGradient(
                        colors: style.previewColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 50, height: 50)
                
                Text(style.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(BonfireSpacing.md)
            .frame(maxWidth: .infinity)
            .background(isSelected ? BonfireColors.accent.opacity(0.15) : BonfireColors.backgroundSecondary)
            .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.md))
            .overlay(
                RoundedRectangle(cornerRadius: BonfireRadius.md)
                    .strokeBorder(isSelected ? BonfireColors.accent : .clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

struct StageIndicator: View {
    let stage: WorkflowStage
    let currentStage: WorkflowStage
    let completedStages: Set<WorkflowStage>
    
    private var isActive: Bool {
        stage == currentStage
    }
    
    private var isCompleted: Bool {
        completedStages.contains(stage)
    }
    
    var body: some View {
        VStack(spacing: BonfireSpacing.xs) {
            ZStack {
                Circle()
                    .fill(isCompleted ? stage.color : (isActive ? stage.color.opacity(0.2) : BonfireColors.backgroundSecondary))
                    .frame(width: 40, height: 40)
                
                if isActive {
                    Circle()
                        .strokeBorder(stage.color, lineWidth: 2)
                        .frame(width: 40, height: 40)
                }
                
                Image(systemName: isCompleted ? "checkmark" : stage.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isCompleted ? .white : (isActive ? stage.color : BonfireColors.textMuted))
            }
            
            Text(stage.displayName)
                .font(.caption2)
                .foregroundStyle(isActive || isCompleted ? BonfireColors.textPrimary : BonfireColors.textMuted)
        }
        .opacity(isActive || isCompleted ? 1 : 0.5)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: BonfireSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundStyle(BonfireColors.textMuted)
            
            Text(title)
                .font(.headline)
            
            Text(message)
                .font(.subheadline)
                .foregroundStyle(BonfireColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(BonfireSpacing.xl)
    }
}

#Preview("Components") {
    ScrollView {
        VStack(spacing: 20) {
            BonfireTextField(title: "Project Name", placeholder: "MyApp", text: .constant(""))
            
            BonfireTextEditor(title: "Description", placeholder: "Describe your app...", text: .constant(""))
            
            PrimaryButton("Create App", icon: "sparkles") {}
            
            SecondaryButton("Cancel", icon: "xmark") {}
            
            HStack {
                ForEach(DesignStyle.allCases) { style in
                    StyleOptionCard(style: style, isSelected: style == .modern) {}
                }
            }
            
            HStack {
                ForEach([WorkflowStage.planning, .generating, .validating], id: \.self) { stage in
                    StageIndicator(
                        stage: stage,
                        currentStage: .generating,
                        completedStages: [.planning]
                    )
                }
            }
        }
        .padding()
    }
}
