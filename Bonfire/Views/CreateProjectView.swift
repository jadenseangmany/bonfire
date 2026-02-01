import SwiftUI
import SwiftData

/// Main view for creating new SwiftUI app prototypes
struct CreateProjectView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = CreateViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: BonfireSpacing.lg) {
                    // Header
                    headerSection
                    
                    if viewModel.isProcessing {
                        // Progress view during creation
                        WorkflowProgressView(
                            currentStage: viewModel.currentStage,
                            completedStages: viewModel.completedStages,
                            statusMessage: viewModel.statusMessage,
                            progress: viewModel.progress
                        )
                    } else if viewModel.isComplete {
                        // Success view
                        successSection
                    } else {
                        // Input form
                        formSection
                    }
                }
                .padding()
            }
            .background(BonfireColors.backgroundPrimary)
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // MARK: - Header
    
    private var headerSection: some View {
        VStack(spacing: BonfireSpacing.sm) {
            Image(systemName: "flame.fill")
                .font(.system(size: 48))
                .foregroundStyle(BonfireColors.accentGradient)
            
            Text("Create SwiftUI App")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Describe your app and we'll build it")
                .font(.subheadline)
                .foregroundStyle(BonfireColors.textSecondary)
        }
        .padding(.top, BonfireSpacing.lg)
    }
    
    // MARK: - Form
    
    private var formSection: some View {
        VStack(spacing: BonfireSpacing.lg) {
            // App Description
            BonfireTextEditor(
                title: "What would you like to build?",
                placeholder: "Describe your app in detail. For example: A meditation app with a calming blue gradient theme, featuring a home screen with daily meditation suggestions...",
                text: $viewModel.appDescription,
                minHeight: 150
            )
            
            // Project Name and Bundle ID
            HStack(spacing: BonfireSpacing.md) {
                BonfireTextField(
                    title: "Project Name",
                    placeholder: "MyApp",
                    text: $viewModel.projectName
                )
                
                BonfireTextField(
                    title: "Bundle ID",
                    placeholder: "com.example.myapp",
                    text: $viewModel.bundleId
                )
            }
            
            // Design Style
            VStack(alignment: .leading, spacing: BonfireSpacing.sm) {
                Text("Design Style")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(BonfireColors.textSecondary)
                
                HStack(spacing: BonfireSpacing.sm) {
                    ForEach(DesignStyle.allCases) { style in
                        StyleOptionCard(
                            style: style,
                            isSelected: viewModel.selectedStyle == style
                        ) {
                            viewModel.selectedStyle = style
                        }
                    }
                }
            }
            
            // Create Button
            PrimaryButton(
                "Create App",
                icon: "sparkles",
                isLoading: viewModel.isProcessing,
                isDisabled: !viewModel.isValid
            ) {
                Task {
                    await viewModel.createProject(modelContext: modelContext)
                }
            }
            .padding(.top, BonfireSpacing.md)
        }
    }
    
    // MARK: - Success
    
    private var successSection: some View {
        VStack(spacing: BonfireSpacing.lg) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.green)
            
            Text("App Created!")
                .font(.title2)
                .fontWeight(.bold)
            
            if let project = viewModel.createdProject {
                VStack(spacing: BonfireSpacing.sm) {
                    Text(project.name)
                        .font(.headline)
                    
                    Text(project.bundleId)
                        .font(.subheadline)
                        .foregroundStyle(BonfireColors.textSecondary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(BonfireColors.backgroundSecondary)
                .clipShape(RoundedRectangle(cornerRadius: BonfireRadius.md))
            }
            
            SecondaryButton("Create Another", icon: "plus") {
                viewModel.reset()
            }
        }
    }
}

#Preview {
    CreateProjectView()
        .modelContainer(for: [Project.self], inMemory: true)
}
