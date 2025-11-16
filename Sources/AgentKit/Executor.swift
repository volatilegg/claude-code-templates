import Foundation
import Logging

/// Executor for running agents and skills
public class Executor {
    private let registry: Registry
    private let logger: Logger

    public init(
        registry: Registry = .shared,
        logger: Logger = Logger(label: "com.agentkit.executor")
    ) {
        self.registry = registry
        self.logger = logger
    }

    // MARK: - Agent Execution

    /// Execute an agent by ID
    public func executeAgent(
        id: String,
        parameters: [String: Any] = [:],
        context: AgentContext = .init()
    ) async throws -> AgentOutput {
        guard let agent = registry.getAgent(id) else {
            logger.error("Agent not found: \(id)")
            return AgentOutput(
                success: false,
                errors: ["Agent not found: \(id)"]
            )
        }

        // Validate required skills
        let validation = registry.validateAgent(agent)
        if !validation.valid {
            let missingSkills = validation.missing.joined(separator: ", ")
            logger.error("Missing required skills for agent \(id): \(missingSkills)")
            return AgentOutput(
                success: false,
                errors: ["Missing required skills: \(missingSkills)"]
            )
        }

        logger.info("Executing agent: \(agent.name)")

        let input = AgentInput(parameters: parameters, context: context)
        do {
            let output = try await agent.execute(input: input)
            logger.info("Agent \(agent.name) completed: \(output.success ? "success" : "failed")")
            return output
        } catch {
            logger.error("Agent execution failed: \(error.localizedDescription)")
            return AgentOutput(
                success: false,
                errors: [error.localizedDescription]
            )
        }
    }

    // MARK: - Skill Execution

    /// Execute a skill by ID
    public func executeSkill(
        id: String,
        action: String,
        parameters: [String: Any] = [:],
        context: SkillContext = .init()
    ) async throws -> SkillOutput {
        guard let skill = registry.getSkill(id) else {
            logger.error("Skill not found: \(id)")
            return SkillOutput(
                success: false,
                errors: ["Skill not found: \(id)"]
            )
        }

        logger.info("Executing skill: \(skill.name) (action: \(action))")

        let input = SkillInput(action: action, parameters: parameters, context: context)
        do {
            let output = try await skill.execute(input: input)
            logger.info("Skill \(skill.name) completed: \(output.success ? "success" : "failed")")
            return output
        } catch {
            logger.error("Skill execution failed: \(error.localizedDescription)")
            return SkillOutput(
                success: false,
                errors: [error.localizedDescription]
            )
        }
    }
}
