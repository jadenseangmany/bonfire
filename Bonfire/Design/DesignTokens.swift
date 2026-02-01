import SwiftUI

/// Design tokens for consistent styling across the app
enum BonfireColors {
    static let accent = Color.orange
    static let accentGradient = LinearGradient(
        colors: [.orange, .red],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let backgroundPrimary = Color(uiColor: .systemBackground)
    static let backgroundSecondary = Color(uiColor: .secondarySystemBackground)
    static let backgroundTertiary = Color(uiColor: .tertiarySystemBackground)
    
    static let textPrimary = Color(uiColor: .label)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    static let textMuted = Color(uiColor: .tertiaryLabel)
    
    static let success = Color.green
    static let warning = Color.yellow
    static let error = Color.red
}

enum BonfireSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
}

enum BonfireRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
}

/// Design style options for generated apps
enum DesignStyle: String, Codable, CaseIterable, Identifiable {
    case minimal
    case modern
    case playful
    case professional
    
    var id: String { rawValue }
    
    var displayName: String {
        rawValue.capitalized
    }
    
    var description: String {
        switch self {
        case .minimal: return "Clean, lots of whitespace, subtle colors"
        case .modern: return "Gradients, blur effects, bold typography"
        case .playful: return "Bright colors, animations, rounded shapes"
        case .professional: return "Neutral colors, clean lines, formal"
        }
    }
    
    var previewColors: [Color] {
        switch self {
        case .minimal: return [.gray.opacity(0.1), .gray.opacity(0.2)]
        case .modern: return [.blue, .purple]
        case .playful: return [.pink, .yellow]
        case .professional: return [.gray, .black]
        }
    }
}

/// Workflow stages for prototyping
enum WorkflowStage: String, CaseIterable, Identifiable {
    case planning
    case generating
    case validating
    case building
    case deploying
    case completed
    case failed
    
    var id: String { rawValue }
    
    var displayName: String {
        rawValue.capitalized
    }
    
    var icon: String {
        switch self {
        case .planning: return "list.clipboard"
        case .generating: return "wand.and.stars"
        case .validating: return "checkmark.shield"
        case .building: return "hammer"
        case .deploying: return "paperplane"
        case .completed: return "checkmark.circle.fill"
        case .failed: return "xmark.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .planning: return .blue
        case .generating: return .purple
        case .validating: return .cyan
        case .building: return .orange
        case .deploying: return .green
        case .completed: return .green
        case .failed: return .red
        }
    }
}
