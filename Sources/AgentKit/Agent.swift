import Foundation

/// Protocol defining an Agent
public protocol Agent {
    /// Unique identifier for the agent
    var id: String { get }

    /// Human-readable name
    var name: String { get }

    /// Description of what the agent does
    var description: String { get }

    /// Version of the agent
    var version: String { get }

    /// Required skills for this agent to function
    var requiredSkills: [String] { get }

    /// Execute the agent with given input
    func execute(input: AgentInput) async throws -> AgentOutput
}

/// Input data for agent execution
public struct AgentInput {
    public let parameters: [String: Any]
    public let context: AgentContext

    public init(parameters: [String: Any] = [:], context: AgentContext = .init()) {
        self.parameters = parameters
        self.context = context
    }
}

/// Context information available to agents
public struct AgentContext {
    public let workingDirectory: String
    public let environment: [String: String]
    public let metadata: [String: Any]

    public init(
        workingDirectory: String = FileManager.default.currentDirectoryPath,
        environment: [String: String] = ProcessInfo.processInfo.environment,
        metadata: [String: Any] = [:]
    ) {
        self.workingDirectory = workingDirectory
        self.environment = environment
        self.metadata = metadata
    }
}

/// Output data from agent execution
public struct AgentOutput {
    public let success: Bool
    public let data: [String: Any]
    public let logs: [String]
    public let errors: [String]

    public init(
        success: Bool,
        data: [String: Any] = [:],
        logs: [String] = [],
        errors: [String] = []
    ) {
        self.success = success
        self.data = data
        self.logs = logs
        self.errors = errors
    }
}

/// Base implementation of an agent
open class BaseAgent: Agent {
    public let id: String
    public let name: String
    public let description: String
    public let version: String
    public let requiredSkills: [String]

    public init(
        id: String,
        name: String,
        description: String,
        version: String = "1.0.0",
        requiredSkills: [String] = []
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.version = version
        self.requiredSkills = requiredSkills
    }

    open func execute(input: AgentInput) async throws -> AgentOutput {
        fatalError("execute(input:) must be implemented by subclass")
    }
}
