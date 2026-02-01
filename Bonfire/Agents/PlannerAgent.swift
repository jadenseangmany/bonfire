import Foundation

/// Agent responsible for analyzing requirements and creating app plans
actor PlannerAgent {
    private let claudeService = ClaudeService()
    
    private let systemPrompt = """
    You are an expert iOS app architect specializing in SwiftUI.
    Your job is to analyze user requirements and create a structured app plan.
    
    Output a JSON object with this structure:
    {
      "appName": "string",
      "description": "string",
      "screens": [
        {
          "name": "ScreenName",
          "description": "What this screen does",
          "components": ["ComponentName1", "ComponentName2"],
          "navigation": [{"to": "OtherScreen", "trigger": "button tap"}]
        }
      ],
      "components": [
        {
          "name": "ComponentName",
          "description": "Reusable component description",
          "props": [{"name": "title", "type": "String", "required": true}],
          "reusable": true
        }
      ],
      "dataModels": [
        {
          "name": "ModelName",
          "properties": [{"name": "id", "type": "UUID"}, {"name": "title", "type": "String"}]
        }
      ],
      "navigation": "stack" | "tab" | "split",
      "features": ["Dark mode support", "Accessibility", "etc"]
    }
    
    Guidelines:
    - Break complex UIs into reusable components
    - Use meaningful, SwiftUI-style naming (PascalCase for types)
    - Identify shared components that appear on multiple screens
    - Plan for iOS 17+ SwiftUI features
    - Return ONLY valid JSON, no explanations
    """
    
    /// Create an app plan from a natural language description
    func createPlan(description: String, style: DesignStyle) async throws -> String {
        let userMessage = """
        Create an app plan for: \(description)
        
        Design style: \(style.rawValue). Factor this into component choices and UI structure.
        """
        
        let response = try await claudeService.sendMessage(
            system: systemPrompt,
            userMessage: userMessage
        )
        
        // Extract JSON from response (handle markdown code blocks)
        return extractJSON(from: response)
    }
    
    private func extractJSON(from response: String) -> String {
        // Try to extract JSON from markdown code block
        if let jsonMatch = response.range(of: "```(?:json)?\\s*([\\s\\S]*?)```", options: .regularExpression) {
            let match = String(response[jsonMatch])
            return match
                .replacingOccurrences(of: "```json", with: "")
                .replacingOccurrences(of: "```", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return response
    }
}
