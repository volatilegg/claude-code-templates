import Foundation

/// Protocol defining a Skill
public protocol Skill {
    /// Unique identifier for the skill
    var id: String { get }

    /// Human-readable name
    var name: String { get }

    /// Description of what the skill does
    var description: String { get }

    /// Version of the skill
    var version: String { get }

    /// Capabilities this skill provides
    var capabilities: [String] { get }

    /// Execute the skill with given input
    func execute(input: SkillInput) async throws -> SkillOutput
}

/// Input data for skill execution
public struct SkillInput {
    public let action: String
    public let parameters: [String: Any]
    public let context: SkillContext

    public init(
        action: String,
        parameters: [String: Any] = [:],
        context: SkillContext = .init()
    ) {
        self.action = action
        self.parameters = parameters
        self.context = context
    }
}

/// Context information available to skills
public struct SkillContext {
    public let workingDirectory: String
    public let environment: [String: String]
    public let permissions: SkillPermissions

    public init(
        workingDirectory: String = FileManager.default.currentDirectoryPath,
        environment: [String: String] = ProcessInfo.processInfo.environment,
        permissions: SkillPermissions = .default
    ) {
        self.workingDirectory = workingDirectory
        self.environment = environment
        self.permissions = permissions
    }
}

/// Permissions for skill execution
public struct SkillPermissions {
    public let canReadFiles: Bool
    public let canWriteFiles: Bool
    public let canExecuteCommands: Bool
    public let canAccessNetwork: Bool

    public static let `default` = SkillPermissions(
        canReadFiles: true,
        canWriteFiles: false,
        canExecuteCommands: false,
        canAccessNetwork: false
    )

    public static let full = SkillPermissions(
        canReadFiles: true,
        canWriteFiles: true,
        canExecuteCommands: true,
        canAccessNetwork: true
    )

    public init(
        canReadFiles: Bool,
        canWriteFiles: Bool,
        canExecuteCommands: Bool,
        canAccessNetwork: Bool
    ) {
        self.canReadFiles = canReadFiles
        self.canWriteFiles = canWriteFiles
        self.canExecuteCommands = canExecuteCommands
        self.canAccessNetwork = canAccessNetwork
    }
}

/// Output data from skill execution
public struct SkillOutput {
    public let success: Bool
    public let result: Any?
    public let logs: [String]
    public let errors: [String]

    public init(
        success: Bool,
        result: Any? = nil,
        logs: [String] = [],
        errors: [String] = []
    ) {
        self.success = success
        self.result = result
        self.logs = logs
        self.errors = errors
    }
}

/// Base implementation of a skill
open class BaseSkill: Skill {
    public let id: String
    public let name: String
    public let description: String
    public let version: String
    public let capabilities: [String]

    public init(
        id: String,
        name: String,
        description: String,
        version: String = "1.0.0",
        capabilities: [String] = []
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.version = version
        self.capabilities = capabilities
    }

    open func execute(input: SkillInput) async throws -> SkillOutput {
        fatalError("execute(input:) must be implemented by subclass")
    }
}
