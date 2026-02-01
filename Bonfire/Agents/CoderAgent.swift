import Foundation

/// Generated component result from the Coder Agent
struct GeneratedComponentResult {
    let name: String
    let filename: String
    let code: String
    let type: ComponentType
}

/// Agent responsible for generating SwiftUI code
actor CoderAgent {
    private let claudeService = ClaudeService()
    
    private let systemPrompt = """
    You are an expert SwiftUI developer. Generate clean, production-ready Swift code.
    
    Guidelines:
    - Use modern SwiftUI (iOS 17+) APIs
    - Include proper property wrappers (@State, @Binding, @Environment, @Observable)
    - Add documentation comments for public interfaces
    - Use SF Symbols for icons
    - Implement dark mode support
    - Add #Preview macros for all views
    - Use semantic colors and dynamic type
    - Follow Apple Human Interface Guidelines
    - Handle optional states gracefully
    - Use proper Swift naming conventions
    
    Return ONLY the Swift code, no explanations or markdown.
    """
    
    private let stylePrompts: [DesignStyle: String] = [
        .minimal: "Use minimal design: lots of whitespace, subtle colors, clean lines, no gradients.",
        .modern: "Use modern design: gradients, blur effects, rounded corners (16-20pt), bold typography.",
        .playful: "Use playful design: bright colors, rounded shapes, subtle animations, fun micro-interactions.",
        .professional: "Use professional design: neutral colors, clean lines, formal typography, subtle shadows."
    ]
    
    /// Generate components from an app plan
    func generateComponents(
        from planJSON: String,
        style: DesignStyle
    ) async throws -> [GeneratedComponentResult] {
        var components: [GeneratedComponentResult] = []
        
        // Parse plan to extract what needs to be generated
        // For MVP, generate a sample set of components
        
        // Generate main ContentView
        let contentView = try await generateView(
            name: "ContentView",
            description: "Main app content based on: \(planJSON.prefix(500))",
            style: style
        )
        components.append(contentView)
        
        // Simulate additional components
        try await Task.sleep(for: .milliseconds(500))
        
        return components
    }
    
    /// Generate a single SwiftUI view
    func generateView(
        name: String,
        description: String,
        style: DesignStyle
    ) async throws -> GeneratedComponentResult {
        let styleGuide = stylePrompts[style] ?? ""
        
        let userMessage = """
        Create a SwiftUI View called "\(name)".
        
        Description: \(description)
        
        \(styleGuide)
        
        Generate the complete Swift file including imports and preview.
        """
        
        let code = try await claudeService.sendMessage(
            system: systemPrompt,
            userMessage: userMessage
        )
        
        // Clean up code (remove markdown if present)
        let cleanCode = code
            .replacingOccurrences(of: "```swift", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        return GeneratedComponentResult(
            name: name,
            filename: "\(name).swift",
            code: cleanCode,
            type: .view
        )
    }
    
    /// Generate a data model
    func generateModel(
        name: String,
        properties: [(name: String, type: String)]
    ) -> GeneratedComponentResult {
        let propsCode = properties
            .map { prop in
                "\(prop.name == "id" ? "let" : "var") \(prop.name): \(prop.type)"
            }
            .joined(separator: "\n    ")
        
        let code = """
        import Foundation
        
        struct \(name): Identifiable, Codable, Hashable {
            \(propsCode)
        }
        """
        
        return GeneratedComponentResult(
            name: name,
            filename: "\(name).swift",
            code: code,
            type: .model
        )
    }
}
