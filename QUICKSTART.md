# AgentKit Quick Start Guide

Get up and running with AgentKit in 5 minutes!

## Installation

### Option 1: Using Make (Recommended)

```bash
# Build and install
make install

# Verify installation
agent-cli --version
mcp-server --version
```

### Option 2: Manual Build

```bash
# Build release version
swift build -c release

# Copy binaries
sudo cp .build/release/agent-cli /usr/local/bin/
sudo cp .build/release/mcp-server /usr/local/bin/
```

## Your First Agent

### Step 1: Install Example Skills

```bash
agent-cli install Examples/FileReaderSkill
agent-cli install Examples/DataProcessorSkill
```

### Step 2: Install Example Agent

```bash
agent-cli install Examples/DataAnalyzerAgent
```

### Step 3: List Installed Agents and Skills

```bash
agent-cli list
```

You should see:
```
=== Agents ===
• Data Analyzer Agent (data-analyzer) - v1.0.0

=== Skills ===
• File Reader Skill (file-reader) - v1.0.0
• Data Processor Skill (data-processor) - v1.0.0
```

### Step 4: Run Your First Agent

Analyze the sample CSV file:

```bash
agent-cli run data-analyzer --type agent --params '{
  "filePath": "Examples/sample-data.csv",
  "analyzeColumn": "salary"
}'
```

Expected output:
```
✓ Agent executed successfully

Logs:
  Starting analysis of file: Examples/sample-data.csv
  File read successfully
  CSV parsed: 7 rows
  Analyzing column: salary
  Average of salary: 83571.43
  Sum of salary: 585000.0

Data:
  rowCount: 7
  average_salary: 83571.42857142857
  sum_salary: 585000.0
```

## Using Skills Directly

### Read a File

```bash
agent-cli run file-reader --type skill --action read --params '{
  "path": "Examples/sample-data.csv"
}'
```

### Search in a File

```bash
agent-cli run file-reader --type skill --action search --params '{
  "path": "Examples/sample-data.csv",
  "pattern": "Engineering"
}'
```

### Parse CSV Data

```bash
agent-cli run data-processor --type skill --action parse-csv --params '{
  "data": "name,age\\nAlice,30\\nBob,25",
  "hasHeader": true
}'
```

## Creating Your First Custom Skill

### 1. Create Directory Structure

```bash
mkdir -p MySkills/HelloWorld
cd MySkills/HelloWorld
```

### 2. Create manifest.json

```json
{
  "id": "hello-world",
  "name": "Hello World Skill",
  "description": "A simple greeting skill",
  "version": "1.0.0",
  "type": "skill",
  "entryPoint": "HelloWorld.swift",
  "dependencies": [],
  "author": "Your Name"
}
```

### 3. Create HelloWorld.swift

```swift
import Foundation
import AgentKit

class HelloWorldSkill: BaseSkill {
    init() {
        super.init(
            id: "hello-world",
            name: "Hello World Skill",
            description: "A simple greeting skill",
            version: "1.0.0",
            capabilities: ["greet"]
        )
    }

    override func execute(input: SkillInput) async throws -> SkillOutput {
        switch input.action {
        case "greet":
            let name = input.parameters["name"] as? String ?? "World"
            return SkillOutput(
                success: true,
                result: "Hello, \\(name)!",
                logs: ["Greeted \\(name)"]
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

### 4. Install and Test

```bash
cd ../..
agent-cli install MySkills/HelloWorld

agent-cli run hello-world --type skill --action greet --params '{
  "name": "AgentKit"
}'
```

## Using as MCP Server

### 1. Start the MCP Server

```bash
mcp-server
```

### 2. Configure Claude Desktop

Add to `~/Library/Application Support/Claude/claude_desktop_config.json`:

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

### 3. Restart Claude Desktop

Your agents and skills will now be available as tools in Claude!

## Loading from Git

Install agents/skills from GitHub:

```bash
agent-cli install https://github.com/username/my-awesome-agent.git
```

## Common Commands

```bash
# List all installed agents and skills
agent-cli list

# List only agents
agent-cli list --type agent

# List with verbose information
agent-cli list --verbose

# Show detailed information
agent-cli info data-analyzer --type agent
agent-cli info file-reader --type skill

# Uninstall
agent-cli uninstall data-analyzer --type agent
agent-cli uninstall file-reader --type skill
```

## Tips & Tricks

### 1. Environment Variables

Set default paths:
```bash
export AGENTKIT_HOME="$HOME/.agentkit"
export AGENTKIT_AGENTS="$AGENTKIT_HOME/agents"
export AGENTKIT_SKILLS="$AGENTKIT_HOME/skills"
```

### 2. Shell Aliases

Add to your `.bashrc` or `.zshrc`:
```bash
alias ak='agent-cli'
alias ak-list='agent-cli list --verbose'
alias ak-run='agent-cli run'
```

### 3. JSON Parameters

For complex parameters, use a JSON file:
```bash
agent-cli run data-analyzer --type agent --params @params.json
```

### 4. Piping Output

Process agent output with jq:
```bash
agent-cli run data-analyzer --type agent --params '{}' | jq '.data'
```

## Next Steps

1. **Explore Examples**: Check out the `Examples/` directory for more agents and skills
2. **Read the Docs**: See `README.md` for comprehensive documentation
3. **Create Your Own**: Build custom agents and skills for your workflows
4. **Contribute**: Share your agents and skills with the community

## Troubleshooting

### "Command not found: agent-cli"

Ensure `/usr/local/bin` is in your PATH:
```bash
echo 'export PATH="/usr/local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### "Agent/Skill not found"

Make sure you've installed it:
```bash
agent-cli list
```

### "Missing required skills"

Install the required skills:
```bash
agent-cli info your-agent --type agent
# Check the "Required Skills" section
# Install each required skill
```

## Resources

- **Documentation**: `README.md`
- **Contributing**: `CONTRIBUTING.md`
- **Examples**: `Examples/` directory
- **Tests**: `Tests/` directory

## Support

Need help? Open an issue on GitHub!

Happy coding with AgentKit! 🚀
