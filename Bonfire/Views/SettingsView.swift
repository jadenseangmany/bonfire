import SwiftUI

/// Settings view for API keys and configuration
struct SettingsView: View {
    @AppStorage("anthropicAPIKey") private var anthropicAPIKey = ""
    @AppStorage("githubToken") private var githubToken = ""
    @AppStorage("githubRepo") private var githubRepo = ""
    @AppStorage("serverURL") private var serverURL = "http://localhost:3000"
    
    @State private var showingAPIKeyInfo = false
    
    var body: some View {
        NavigationStack {
            Form {
                // AI Configuration
                Section {
                    SecureInputField(
                        title: "Anthropic API Key",
                        text: $anthropicAPIKey,
                        placeholder: "sk-ant-..."
                    )
                } header: {
                    Text("AI Configuration")
                } footer: {
                    Text("Required for code generation. Get your key from console.anthropic.com")
                }
                
                // Build Configuration
                Section {
                    BonfireFormField(
                        title: "Server URL",
                        text: $serverURL,
                        placeholder: "http://localhost:3000"
                    )
                    
                    SecureInputField(
                        title: "GitHub Token",
                        text: $githubToken,
                        placeholder: "ghp_..."
                    )
                    
                    BonfireFormField(
                        title: "GitHub Repository",
                        text: $githubRepo,
                        placeholder: "owner/repo"
                    )
                } header: {
                    Text("Build Pipeline")
                } footer: {
                    Text("Configure for remote iOS builds via GitHub Actions")
                }
                
                // About
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(BonfireColors.textSecondary)
                    }
                    
                    Link(destination: URL(string: "https://github.com")!) {
                        HStack {
                            Text("Source Code")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .foregroundStyle(BonfireColors.textMuted)
                        }
                    }
                    
                    Link(destination: URL(string: "https://docs.anthropic.com")!) {
                        HStack {
                            Text("Claude API Docs")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .foregroundStyle(BonfireColors.textMuted)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

struct SecureInputField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    
    @State private var isRevealed = false
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                
                if isRevealed {
                    TextField(placeholder, text: $text)
                        .font(.system(.body, design: .monospaced))
                } else {
                    SecureField(placeholder, text: $text)
                        .font(.system(.body, design: .monospaced))
                }
            }
            
            Button {
                isRevealed.toggle()
            } label: {
                Image(systemName: isRevealed ? "eye.slash" : "eye")
                    .foregroundStyle(BonfireColors.textMuted)
            }
            .buttonStyle(.plain)
        }
    }
}

struct BonfireFormField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
            
            TextField(placeholder, text: $text)
                .font(.system(.body, design: .monospaced))
        }
    }
}

#Preview {
    SettingsView()
}
