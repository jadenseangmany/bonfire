# 🔥 Bonfire

**Agentic SwiftUI Prototyping Platform**

Describe your app idea in natural language and Bonfire will design, generate, build, and deploy it to TestFlight automatically.

<p align="center">
  <img src="docs/screenshot.png" alt="Bonfire Dashboard" width="800">
</p>

## ✨ Features

- **AI-Powered Planning** - Analyzes your requirements and creates a structured app architecture
- **SwiftUI Code Generation** - Generates production-ready SwiftUI code with modern iOS 17+ patterns
- **MCP Tool Orchestration** - Uses Model Context Protocol for standardized AI-tool integration
- **Multi-Agent Workflow** - Coordinates planning, coding, validation, and memory agents
- **iOS Build Pipeline** - Automatically creates Xcode projects and triggers remote builds
- **TestFlight Distribution** - Deploys built apps directly to TestFlight for beta testing

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Web Dashboard                             │
│                  (Real-time WebSocket updates)                   │
└───────────────────────────┬─────────────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────────────┐
│                     Agent Orchestrator                           │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐        │
│  │ Planner  │  │  Coder   │  │Validator │  │  Memory  │        │
│  │  Agent   │  │  Agent   │  │  Agent   │  │  System  │        │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘        │
└───────────────────────────┬─────────────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────────────┐
│                       MCP Server                                 │
│  Tools: generate_swiftui | create_project | trigger_build | ... │
│  Resources: SwiftUI templates, patterns, examples               │
└───────────────────────────┬─────────────────────────────────────┘
                            │
┌───────────────────────────▼─────────────────────────────────────┐
│                    iOS Build Pipeline                            │
│  Xcode Generator → GitHub Actions → Code Signing → TestFlight   │
└─────────────────────────────────────────────────────────────────┘
```

## 🚀 Quick Start

### Prerequisites

- Node.js 20+
- Anthropic API key
- Apple Developer account (for TestFlight)

### Installation

```bash
# Clone the repository
git clone https://github.com/your-org/bonfire.git
cd bonfire

# Install dependencies
npm install

# Copy environment variables
cp .env.example .env

# Add your API keys to .env
# ANTHROPIC_API_KEY=sk-ant-...

# Start the development server
npm run dev
```

### Usage

1. Open http://localhost:3000 in your browser
2. Describe your app idea in detail
3. Choose a design style
4. Click "Create App" and watch the magic happen!

## 🛠️ MCP Tools

Bonfire exposes the following MCP tools for AI orchestration:

| Tool | Description |
|------|-------------|
| `generate_swiftui_component` | Generate SwiftUI views from natural language |
| `create_xcode_project` | Create complete Xcode project structure |
| `trigger_build` | Start a remote iOS build via GitHub Actions |
| `get_build_status` | Check current build status |
| `deploy_testflight` | Submit IPA to TestFlight |
| `validate_swift_code` | Validate Swift syntax and best practices |

## 🤖 Agent System

### Planning Agent
Analyzes user requirements and creates a structured app plan:
- Screen breakdown
- Component identification
- Navigation flow
- Data models

### Coder Agent
Generates SwiftUI code with:
- iOS 17+ modern APIs
- Style-aware design (minimal, modern, playful, professional)
- Dark mode support
- Accessibility features

### Validator Agent
Ensures code quality:
- Swift syntax validation
- SwiftUI best practices
- Circular dependency detection
- Build error prediction

### Memory System
Persists project context:
- Project metadata
- Generated components
- Build history
- Conversation context

## 📦 Build Pipeline

### Local Development
```bash
npm run dev      # Start development server
npm run build    # Build TypeScript
npm test         # Run tests
```

### iOS Builds
Builds are triggered via GitHub Actions on macOS runners:

1. Source code uploaded to GitHub
2. Workflow triggered with project parameters
3. Xcode builds and signs the app
4. IPA uploaded to TestFlight via altool

Required secrets:
- `BUILD_CERTIFICATE_BASE64` - Distribution certificate
- `P12_PASSWORD` - Certificate password
- `PROVISION_PROFILE_BASE64` - Provisioning profile
- `APP_STORE_CONNECT_KEY_ID` - App Store Connect API key
- `APP_STORE_CONNECT_ISSUER_ID` - API issuer ID
- `APP_STORE_CONNECT_PRIVATE_KEY` - API private key

## 📁 Project Structure

```
bonfire/
├── src/
│   ├── agents/           # AI agent implementations
│   │   ├── orchestrator.ts
│   │   ├── planner.ts
│   │   ├── coder.ts
│   │   ├── validator.ts
│   │   └── memory.ts
│   ├── mcp/              # MCP server and tools
│   │   ├── server.ts
│   │   ├── tools/
│   │   └── resources/
│   ├── server/           # Express API server
│   │   └── index.ts
│   └── web/              # Dashboard UI
│       ├── index.html
│       ├── styles.css
│       └── app.js
├── .github/
│   └── workflows/
│       └── ios-build.yml
├── generated/            # Generated Xcode projects
└── package.json
```

## 🔧 Configuration

### Environment Variables

```env
# Required
ANTHROPIC_API_KEY=sk-ant-...

# Optional - App Store Connect
APP_STORE_CONNECT_KEY_ID=
APP_STORE_CONNECT_ISSUER_ID=
APP_STORE_CONNECT_PRIVATE_KEY_PATH=

# Optional - GitHub Actions
GITHUB_TOKEN=
GITHUB_REPO=owner/repo

# Server
PORT=3000
```

## 📄 License

MIT License - see LICENSE file for details.

## 🙏 Acknowledgments

- Built with [Model Context Protocol](https://modelcontextprotocol.io)
- Powered by [Anthropic Claude](https://anthropic.com)
- Designed with collaboration from Apple engineers
