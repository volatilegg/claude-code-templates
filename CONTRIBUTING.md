# Contributing to AgentKit

Thank you for your interest in contributing to AgentKit! This document provides guidelines and instructions for contributing.

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers and help them get started
- Focus on constructive feedback
- Respect differing viewpoints and experiences

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in Issues
2. Create a new issue with:
   - Clear, descriptive title
   - Steps to reproduce
   - Expected vs actual behavior
   - Swift version and platform
   - Relevant logs or error messages

### Suggesting Features

1. Check if the feature has already been suggested
2. Create a new issue with:
   - Clear description of the feature
   - Use cases and benefits
   - Possible implementation approach
   - Examples of similar features in other tools

### Contributing Code

1. **Fork the Repository**
   ```bash
   git clone https://github.com/yourusername/AgentKit.git
   cd AgentKit
   ```

2. **Create a Branch**
   ```bash
   git checkout -b feature/your-feature-name
   # or
   git checkout -b fix/your-bug-fix
   ```

3. **Make Your Changes**
   - Follow the coding style (see below)
   - Add tests for new functionality
   - Update documentation as needed
   - Ensure all tests pass

4. **Commit Your Changes**
   ```bash
   git add .
   git commit -m "feat: add new feature"
   # or
   git commit -m "fix: resolve issue with..."
   ```

   Use conventional commit messages:
   - `feat:` - New feature
   - `fix:` - Bug fix
   - `docs:` - Documentation changes
   - `test:` - Adding or updating tests
   - `refactor:` - Code refactoring
   - `perf:` - Performance improvements
   - `chore:` - Maintenance tasks

5. **Push and Create Pull Request**
   ```bash
   git push origin feature/your-feature-name
   ```
   Then create a pull request on GitHub.

## Coding Style

### Swift Style Guide

Follow Swift API Design Guidelines:

- Use clear, descriptive names
- Prefer clarity over brevity
- Use camelCase for properties and methods
- Use PascalCase for types
- Include documentation comments for public APIs

Example:
```swift
/// Executes an agent with the provided input parameters.
///
/// - Parameters:
///   - id: The unique identifier of the agent to execute
///   - parameters: A dictionary of parameters to pass to the agent
/// - Returns: The output from the agent execution
/// - Throws: An error if the agent is not found or execution fails
public func executeAgent(
    id: String,
    parameters: [String: Any] = [:]
) async throws -> AgentOutput {
    // Implementation
}
```

### Code Organization

- One type per file (with related nested types acceptable)
- Group related functionality using `// MARK: -` comments
- Keep functions focused and single-purpose
- Use dependency injection for testability

### Testing

- Write unit tests for all new functionality
- Aim for high test coverage
- Test edge cases and error conditions
- Use descriptive test names

Example:
```swift
func testAgentExecutionWithValidInput() async throws {
    // Arrange
    let agent = MockAgent()
    let input = AgentInput(parameters: ["key": "value"])

    // Act
    let output = try await agent.execute(input: input)

    // Assert
    XCTAssertTrue(output.success)
    XCTAssertEqual(output.data["result"] as? String, "expected")
}
```

## Creating Agents and Skills

When contributing example agents or skills:

1. **Create a Directory**
   ```
   Examples/YourAgent/
   ├── manifest.json
   ├── YourAgent.swift
   └── README.md (optional)
   ```

2. **Include Complete Manifest**
   - All required fields
   - Accurate dependencies
   - Clear description
   - Semantic versioning

3. **Write Clear Documentation**
   - What the agent/skill does
   - Required parameters
   - Expected outputs
   - Usage examples

4. **Add Tests**
   - Create a test file in `Tests/`
   - Test all actions/functionality
   - Include integration tests if applicable

## Documentation

- Update README.md for user-facing changes
- Add inline documentation for public APIs
- Include code examples where helpful
- Update CHANGELOG.md (if exists)

## Review Process

1. Maintainers will review your pull request
2. Feedback may be provided for improvements
3. Once approved, your PR will be merged
4. Your contribution will be acknowledged

## Development Setup

### Prerequisites
- Swift 5.9+
- macOS 13+ or Linux
- Git

### Building
```bash
swift build
```

### Testing
```bash
swift test
```

### Running Locally
```bash
# Build and run CLI
swift run agent-cli list

# Build and run MCP server
swift run mcp-server
```

## Project Structure

Understanding the codebase:

```
Sources/
├── AgentKit/          # Core library
│   ├── Agent.swift    # Agent protocol and implementations
│   ├── Skill.swift    # Skill protocol and implementations
│   ├── Registry.swift # Management of agents/skills
│   ├── Loader.swift   # Loading from various sources
│   └── Executor.swift # Execution engine
├── AgentCLI/          # Command-line interface
│   └── main.swift     # CLI implementation
└── MCPServer/         # MCP server
    └── main.swift     # Server implementation
```

## Getting Help

- Open an issue for questions
- Join discussions in Issues/Discussions
- Contact maintainers

## License

By contributing, you agree that your contributions will be licensed under the same license as the project.

## Recognition

Contributors will be acknowledged in:
- README.md (Contributors section)
- Release notes
- CHANGELOG.md

Thank you for contributing to AgentKit!
