import SwiftUI
import SwiftData

/// ViewModel for the project creation workflow
@Observable
final class CreateViewModel {
    // Form inputs
    var appDescription = ""
    var projectName = ""
    var bundleId = ""
    var selectedStyle: DesignStyle = .modern
    
    // Workflow state
    var isProcessing = false
    var isComplete = false
    var currentStage: WorkflowStage = .planning
    var completedStages: Set<WorkflowStage> = []
    var statusMessage = "Initializing..."
    var progress: Double = 0
    
    // Result
    var createdProject: Project?
    var errorMessage: String?
    
    // Services
    private let claudeService = ClaudeService()
    private let plannerAgent = PlannerAgent()
    private let coderAgent = CoderAgent()
    private let validatorAgent = ValidatorAgent()
    
    /// Validation check for form
    var isValid: Bool {
        !appDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !bundleId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    /// Create a new project with the current form values
    @MainActor
    func createProject(modelContext: ModelContext) async {
        guard isValid else { return }
        
        isProcessing = true
        isComplete = false
        errorMessage = nil
        progress = 0
        completedStages = []
        
        // Create project in SwiftData
        let project = Project(
            name: projectName,
            bundleId: bundleId,
            appDescription: appDescription,
            style: selectedStyle
        )
        modelContext.insert(project)
        
        do {
            // Stage 1: Planning
            await updateStage(.planning, message: "Analyzing requirements...")
            project.status = .planning
            
            let plan = try await plannerAgent.createPlan(
                description: appDescription,
                style: selectedStyle
            )
            project.planJSON = plan
            await completeStage(.planning)
            
            // Stage 2: Generating
            await updateStage(.generating, message: "Generating SwiftUI components...")
            project.status = .generating
            
            let components = try await coderAgent.generateComponents(
                from: plan,
                style: selectedStyle
            )
            
            for component in components {
                let generatedComponent = GeneratedComponent(
                    name: component.name,
                    filename: component.filename,
                    code: component.code,
                    componentType: component.type
                )
                generatedComponent.project = project
                modelContext.insert(generatedComponent)
            }
            await completeStage(.generating)
            
            // Stage 3: Validating
            await updateStage(.validating, message: "Validating generated code...")
            project.status = .validating
            
            let validationResult = try await validatorAgent.validate(components: components)
            if !validationResult.isValid {
                statusMessage = "Fixing validation issues..."
                // In production: iterate to fix issues
            }
            await completeStage(.validating)
            
            // Stage 4: Building (simulated for now)
            await updateStage(.building, message: "Creating Xcode project...")
            project.status = .building
            
            // Create build record
            let build = Build(
                buildNumber: String(Int.random(in: 1000...9999)),
                version: "1.0.0"
            )
            build.project = project
            build.status = .inProgress
            modelContext.insert(build)
            
            // Simulate build time
            try await Task.sleep(for: .seconds(2))
            build.status = .completed
            build.completedAt = Date()
            await completeStage(.building)
            
            // Stage 5: Deploying (simulated)
            await updateStage(.deploying, message: "Preparing for TestFlight...")
            project.status = .deploying
            
            try await Task.sleep(for: .seconds(1))
            project.testFlightURL = "https://testflight.apple.com/join/EXAMPLE"
            build.testFlightURL = project.testFlightURL
            await completeStage(.deploying)
            
            // Complete
            project.status = .completed
            createdProject = project
            currentStage = .completed
            progress = 1.0
            statusMessage = "App created successfully!"
            isComplete = true
            
        } catch {
            project.status = .failed
            project.errorMessage = error.localizedDescription
            currentStage = .failed
            errorMessage = error.localizedDescription
            statusMessage = "Error: \(error.localizedDescription)"
        }
        
        isProcessing = false
    }
    
    /// Reset form for new project
    func reset() {
        appDescription = ""
        projectName = ""
        bundleId = ""
        selectedStyle = .modern
        isProcessing = false
        isComplete = false
        currentStage = .planning
        completedStages = []
        statusMessage = "Initializing..."
        progress = 0
        createdProject = nil
        errorMessage = nil
    }
    
    // MARK: - Private Helpers
    
    @MainActor
    private func updateStage(_ stage: WorkflowStage, message: String) async {
        currentStage = stage
        statusMessage = message
        
        // Calculate progress based on stage
        let stages: [WorkflowStage] = [.planning, .generating, .validating, .building, .deploying]
        if let index = stages.firstIndex(of: stage) {
            progress = Double(index) / Double(stages.count)
        }
    }
    
    @MainActor
    private func completeStage(_ stage: WorkflowStage) async {
        completedStages.insert(stage)
        
        let stages: [WorkflowStage] = [.planning, .generating, .validating, .building, .deploying]
        if let index = stages.firstIndex(of: stage) {
            progress = Double(index + 1) / Double(stages.count)
        }
    }
}
