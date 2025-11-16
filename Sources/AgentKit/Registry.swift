import Foundation
import Logging

/// Registry for managing agents and skills
public class Registry {
    private var agents: [String: Agent] = [:]
    private var skills: [String: Skill] = [:]
    private let logger: Logger

    public static let shared = Registry()

    public init(logger: Logger = Logger(label: "com.agentkit.registry")) {
        self.logger = logger
    }

    // MARK: - Agent Management

    /// Register an agent
    public func registerAgent(_ agent: Agent) {
        agents[agent.id] = agent
        logger.info("Registered agent: \(agent.id) (\(agent.name))")
    }

    /// Get an agent by ID
    public func getAgent(_ id: String) -> Agent? {
        return agents[id]
    }

    /// List all registered agents
    public func listAgents() -> [Agent] {
        return Array(agents.values)
    }

    /// Unregister an agent
    public func unregisterAgent(_ id: String) {
        agents.removeValue(forKey: id)
        logger.info("Unregistered agent: \(id)")
    }

    // MARK: - Skill Management

    /// Register a skill
    public func registerSkill(_ skill: Skill) {
        skills[skill.id] = skill
        logger.info("Registered skill: \(skill.id) (\(skill.name))")
    }

    /// Get a skill by ID
    public func getSkill(_ id: String) -> Skill? {
        return skills[id]
    }

    /// List all registered skills
    public func listSkills() -> [Skill] {
        return Array(skills.values)
    }

    /// Unregister a skill
    public func unregisterSkill(_ id: String) {
        skills.removeValue(forKey: id)
        logger.info("Unregistered skill: \(id)")
    }

    // MARK: - Validation

    /// Check if an agent's required skills are available
    public func validateAgent(_ agent: Agent) -> (valid: Bool, missing: [String]) {
        let availableSkillIds = Set(skills.keys)
        let requiredSkillIds = Set(agent.requiredSkills)
        let missingSkills = requiredSkillIds.subtracting(availableSkillIds)

        return (missingSkills.isEmpty, Array(missingSkills))
    }

    /// Clear all registered agents and skills
    public func clear() {
        agents.removeAll()
        skills.removeAll()
        logger.info("Cleared registry")
    }
}

/// Manifest for an agent or skill package
public struct PackageManifest: Codable {
    public let id: String
    public let name: String
    public let description: String
    public let version: String
    public let type: PackageType
    public let entryPoint: String
    public let dependencies: [String]
    public let author: String?
    public let repository: String?

    public enum PackageType: String, Codable {
        case agent
        case skill
    }

    public init(
        id: String,
        name: String,
        description: String,
        version: String,
        type: PackageType,
        entryPoint: String,
        dependencies: [String] = [],
        author: String? = nil,
        repository: String? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.version = version
        self.type = type
        self.entryPoint = entryPoint
        self.dependencies = dependencies
        self.author = author
        self.repository = repository
    }
}
