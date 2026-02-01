import Foundation

/// Validation result from the Validator Agent
struct ValidationResult {
    let isValid: Bool
    let issues: [ValidationIssue]
    let suggestions: [String]
}

struct ValidationIssue {
    let line: Int
    let severity: Severity
    let message: String
    
    enum Severity {
        case error, warning, suggestion
    }
}

/// Agent responsible for validating generated Swift code
actor ValidatorAgent {
    
    /// Validate a list of generated components
    func validate(components: [GeneratedComponentResult]) async throws -> ValidationResult {
        var allIssues: [ValidationIssue] = []
        var allSuggestions: [String] = []
        
        for component in components {
            let result = validateCode(component.code, filename: component.filename)
            allIssues.append(contentsOf: result.issues)
            allSuggestions.append(contentsOf: result.suggestions)
        }
        
        let hasErrors = allIssues.contains { $0.severity == .error }
        
        return ValidationResult(
            isValid: !hasErrors,
            issues: allIssues,
            suggestions: allSuggestions
        )
    }
    
    /// Validate a single piece of Swift code
    func validateCode(_ code: String, filename: String) -> ValidationResult {
        var issues: [ValidationIssue] = []
        var suggestions: [String] = []
        let lines = code.components(separatedBy: .newlines)
        
        // Check for balanced braces
        var braceCount = 0
        var bracketCount = 0
        var parenCount = 0
        
        for (index, line) in lines.enumerated() {
            let lineNum = index + 1
            
            braceCount += line.filter { $0 == "{" }.count
            braceCount -= line.filter { $0 == "}" }.count
            bracketCount += line.filter { $0 == "[" }.count
            bracketCount -= line.filter { $0 == "]" }.count
            parenCount += line.filter { $0 == "(" }.count
            parenCount -= line.filter { $0 == ")" }.count
            
            // Check for @State without private
            if line.contains("@State") && !line.contains("private") && line.contains("var") {
                issues.append(ValidationIssue(
                    line: lineNum,
                    severity: .warning,
                    message: "@State properties should be private"
                ))
            }
        }
        
        // Check for unmatched brackets
        if braceCount != 0 {
            issues.append(ValidationIssue(
                line: lines.count,
                severity: .error,
                message: "Unmatched curly braces"
            ))
        }
        
        if bracketCount != 0 {
            issues.append(ValidationIssue(
                line: lines.count,
                severity: .error,
                message: "Unmatched square brackets"
            ))
        }
        
        if parenCount != 0 {
            issues.append(ValidationIssue(
                line: lines.count,
                severity: .error,
                message: "Unmatched parentheses"
            ))
        }
        
        // Check for View protocol conformance
        if filename.contains("View") && !code.contains(": View") {
            issues.append(ValidationIssue(
                line: 1,
                severity: .error,
                message: "SwiftUI views must conform to the View protocol"
            ))
        }
        
        // Add suggestions
        if !code.contains("@Environment") {
            suggestions.append("Consider using @Environment for theme/color scheme support")
        }
        
        if !code.contains(".animation") && !code.contains("withAnimation") {
            suggestions.append("Add animations for smoother user experience")
        }
        
        if !code.contains("#Preview") {
            suggestions.append("Add #Preview for live Xcode previews")
        }
        
        let hasErrors = issues.contains { $0.severity == .error }
        
        return ValidationResult(
            isValid: !hasErrors,
            issues: issues,
            suggestions: suggestions
        )
    }
}
