# AgentKit

A Swift-based framework for building, managing, and distributing AI agents and skills. AgentKit provides both a command-line interface for local management and an MCP (Model Context Protocol) server for integration with AI systems.

## Features

- **Agent System**: Create autonomous agents that can execute complex workflows
- **Skill System**: Build reusable skills with specific capabilities
- **CLI Tool**: Command-line interface for installing and managing agents/skills
- **MCP Server**: Model Context Protocol server for AI integration
- **Flexible Loading**: Load agents and skills from local filesystem or Git repositories
- **Permission Model**: Fine-grained permission control for skill execution
- **Cross-Platform**: Supports macOS and Linux

## Architecture

```
┌─────────────────────────────────────────┐
│           AgentKit Framework            │
├─────────────────────────────────────────┤
│  • Agent Protocol & Base Classes        │
│  • Skill Protocol & Base Classes        │
│  • Registry (Agent/Skill Management)    │
│  • Loader (Filesystem & Git)            │
│  • Executor (Execution Engine)          │
└─────────────────────────────────────────┘
           │                    │
           ▼                    ▼
    ┌─────────────┐      ┌─────────────┐
    │   CLI Tool  │      │ MCP Server  │
    │  agent-cli  │      │ mcp-server  │
    └─────────────┘      └─────────────┘
```

## Installation

### Prerequisites

- Swift 5.9 or later
- macOS 13+ or Linux

### Build from Source

```bash
# Clone the repository
git clone <your-repo-url>
cd AgentKit

# Build the project
swift build -c release

# Install binaries
cp .build/release/agent-cli /usr/local/bin/
cp .build/release/mcp-server /usr/local/bin/
```

## Quick Start

### 1. List Available Agents and Skills

```bash
agent-cli list
```

### 2. Install an Agent or Skill

From local filesystem:
```bash
agent-cli install Examples/FileReaderSkill
```

From Git repository:
```bash
agent-cli install https://github.com/username/my-agent.git
```

### 3. View Agent/Skill Information

```bash
agent-cli info file-reader --type skill
agent-cli info data-analyzer --type agent
```

### 4. Run an Agent

```bash
agent-cli run data-analyzer --type agent --params '{"filePath":"data.csv","analyzeColumn":"age"}'
```

### 5. Run a Skill

```bash
agent-cli run file-reader --type skill --action read --params '{"path":"sample.txt"}'
```

## Using as MCP Server

AgentKit includes an MCP server that exposes agents and skills as tools for AI systems.

### Starting the MCP Server

```bash
mcp-server
```

The server communicates via JSON-RPC 2.0 over stdin/stdout.

### MCP Configuration

Add to your MCP client configuration (e.g., Claude Desktop):

```json
{
  "mcpServers": {
    "agentkit": {
      "command": "/usr/local/bin/mcp-server",
      "args": []
    }
  }
}
```

### Available MCP Methods

- `initialize` - Initialize the MCP connection
- `tools/list` - List all available agents and skills as tools
- `tools/call` - Execute an agent or skill
- `resources/list` - List available resources (agent/skill metadata)

## Creating Agents and Skills

### Project Structure

```
MyAgent/
├── manifest.json              # Package metadata
└── MyAgent.swift              # Implementation
```

### Creating a Skill

1. Create a manifest.json:

```json
{
  "id": "my-skill",
  "name": "My Skill",
  "description": "Description of what the skill does",
  "version": "1.0.0",
  "type": "skill",
  "entryPoint": "MySkill.swift",
  "dependencies": [],
  "author": "Your Name",
  "repository": null
}
```

2. Implement the skill:

```swift
import Foundation
import AgentKit

class MySkill: BaseSkill {
    init() {
        super.init(
            id: "my-skill",
            name: "My Skill",
            description: "Description of what the skill does",
            version: "1.0.0",
            capabilities: ["capability1", "capability2"]
        )
    }

    override func execute(input: SkillInput) async throws -> SkillOutput {
        switch input.action {
        case "action1":
            // Implementation
            return SkillOutput(
                success: true,
                result: "Result",
                logs: ["Action completed"]
            )
        default:
            return SkillOutput(
                success: false,
                errors: ["Unknown action: \\(input.action)"]
            )
        }
    }
}
```

### Creating an Agent

1. Create a manifest.json:

```json
{
  "id": "my-agent",
  "name": "My Agent",
  "description": "Description of what the agent does",
  "version": "1.0.0",
  "type": "agent",
  "entryPoint": "MyAgent.swift",
  "dependencies": ["skill-id-1", "skill-id-2"],
  "author": "Your Name",
  "repository": null
}
```

2. Implement the agent:

```swift
import Foundation
import AgentKit

class MyAgent: BaseAgent {
    private let executor: Executor

    init(executor: Executor = Executor()) {
        self.executor = executor
        super.init(
            id: "my-agent",
            name: "My Agent",
            description: "Description of what the agent does",
            version: "1.0.0",
            requiredSkills: ["skill-id-1", "skill-id-2"]
        )
    }

    override func execute(input: AgentInput) async throws -> AgentOutput {
        var logs: [String] = []
        var data: [String: Any] = [:]

        // Use skills via executor
        let skillOutput = try await executor.executeSkill(
            id: "skill-id-1",
            action: "some-action",
            parameters: ["key": "value"]
        )

        // Process results
        if skillOutput.success {
            logs.append("Skill executed successfully")
            // ... more logic
        }

        return AgentOutput(
            success: true,
            data: data,
            logs: logs
        )
    }
}
```

## Skill Permissions

Skills can request specific permissions:

```swift
public struct SkillPermissions {
    public let canReadFiles: Bool
    public let canWriteFiles: Bool
    public let canExecuteCommands: Bool
    public let canAccessNetwork: Bool
}
```

Default permissions: read-only file access
Full permissions: all capabilities enabled

## Examples

The `Examples/` directory contains working examples:

### FileReaderSkill
A skill for reading and searching files with actions:
- `read` - Read file contents
- `search` - Search for patterns in files
- `list` - List directory contents

### DataProcessorSkill
A skill for processing and transforming data with actions:
- `parse-json` - Parse JSON data
- `parse-csv` - Parse CSV data
- `transform` - Transform data (filter, map)
- `aggregate` - Aggregate data (count, sum, average)

### DataAnalyzerAgent
An agent that combines FileReaderSkill and DataProcessorSkill to analyze CSV files:
- Reads CSV files
- Parses data
- Calculates statistics (average, sum)
- Filters data based on criteria

### Running the Example

```bash
# Install the skills first
agent-cli install Examples/FileReaderSkill
agent-cli install Examples/DataProcessorSkill

# Install the agent
agent-cli install Examples/DataAnalyzerAgent

# Run the agent
agent-cli run data-analyzer --type agent --params '{
  "filePath": "Examples/sample-data.csv",
  "analyzeColumn": "salary",
  "filterKey": "department",
  "filterValue": "Engineering"
}'
```

## Development

### Running Tests

```bash
swift test
```

### Building for Release

```bash
swift build -c release
```

### Project Structure

```
AgentKit/
├── Package.swift              # Swift package manifest
├── Sources/
│   ├── AgentKit/             # Core library
│   │   ├── Agent.swift       # Agent protocol and base class
│   │   ├── Skill.swift       # Skill protocol and base class
│   │   ├── Registry.swift    # Registry for managing agents/skills
│   │   ├── Loader.swift      # Loading from filesystem/Git
│   │   └── Executor.swift    # Execution engine
│   ├── AgentCLI/             # CLI tool
│   │   └── main.swift        # CLI commands
│   └── MCPServer/            # MCP server
│       └── main.swift        # MCP server implementation
├── Tests/
│   └── AgentKitTests/        # Unit tests
├── Agents/                   # Installed agents
├── Skills/                   # Installed skills
└── Examples/                 # Example agents and skills
    ├── FileReaderSkill/
    ├── DataProcessorSkill/
    ├── DataAnalyzerAgent/
    └── sample-data.csv
```

## API Reference

### Core Protocols

#### Agent
```swift
protocol Agent {
    var id: String { get }
    var name: String { get }
    var description: String { get }
    var version: String { get }
    var requiredSkills: [String] { get }
    func execute(input: AgentInput) async throws -> AgentOutput
}
```

#### Skill
```swift
protocol Skill {
    var id: String { get }
    var name: String { get }
    var description: String { get }
    var version: String { get }
    var capabilities: [String] { get }
    func execute(input: SkillInput) async throws -> SkillOutput
}
```

### Registry

```swift
let registry = Registry.shared

// Register
registry.registerAgent(agent)
registry.registerSkill(skill)

// Retrieve
let agent = registry.getAgent("agent-id")
let skill = registry.getSkill("skill-id")

// List
let agents = registry.listAgents()
let skills = registry.listSkills()

// Validate
let (valid, missing) = registry.validateAgent(agent)
```

### Loader

```swift
let loader = Loader()

// Load from directory
try loader.loadFromDirectory("/path/to/agent")

// Load from Git
try await loader.loadFromGit(url: "https://github.com/user/agent.git")

// Scan directory
let manifests = try loader.scanDirectory("/path/to/agents")
```

### Executor

```swift
let executor = Executor()

// Execute agent
let output = try await executor.executeAgent(
    id: "agent-id",
    parameters: ["key": "value"]
)

// Execute skill
let output = try await executor.executeSkill(
    id: "skill-id",
    action: "action-name",
    parameters: ["key": "value"]
)
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

[Specify your license here]

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Submit a pull request
- Contact the maintainers

## Roadmap

- [ ] Dynamic loading of Swift modules
- [ ] Plugin marketplace
- [ ] Web UI for management
- [ ] Docker containerization
- [ ] Remote execution
- [ ] Agent orchestration
- [ ] Enhanced security features
- [ ] Performance monitoring
- [ ] Cloud deployment options
