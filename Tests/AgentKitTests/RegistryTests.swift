import XCTest
@testable import AgentKit

final class RegistryTests: XCTestCase {
    var registry: Registry!

    override func setUp() {
        super.setUp()
        registry = Registry()
    }

    override func tearDown() {
        registry.clear()
        super.tearDown()
    }

    // MARK: - Agent Tests

    func testRegisterAgent() {
        let agent = MockAgent()
        registry.registerAgent(agent)

        let retrieved = registry.getAgent(agent.id)
        XCTAssertNotNil(retrieved)
        XCTAssertEqual(retrieved?.id, agent.id)
        XCTAssertEqual(retrieved?.name, agent.name)
    }

    func testUnregisterAgent() {
        let agent = MockAgent()
        registry.registerAgent(agent)
        registry.unregisterAgent(agent.id)

        let retrieved = registry.getAgent(agent.id)
        XCTAssertNil(retrieved)
    }

    func testListAgents() {
        let agent1 = MockAgent(id: "agent-1")
        let agent2 = MockAgent(id: "agent-2")

        registry.registerAgent(agent1)
        registry.registerAgent(agent2)

        let agents = registry.listAgents()
        XCTAssertEqual(agents.count, 2)
    }

    // MARK: - Skill Tests

    func testRegisterSkill() {
        let skill = MockSkill()
        registry.registerSkill(skill)

        let retrieved = registry.getSkill(skill.id)
        XCTAssertNotNil(retrieved)
        XCTAssertEqual(retrieved?.id, skill.id)
        XCTAssertEqual(retrieved?.name, skill.name)
    }

    func testUnregisterSkill() {
        let skill = MockSkill()
        registry.registerSkill(skill)
        registry.unregisterSkill(skill.id)

        let retrieved = registry.getSkill(skill.id)
        XCTAssertNil(retrieved)
    }

    func testListSkills() {
        let skill1 = MockSkill(id: "skill-1")
        let skill2 = MockSkill(id: "skill-2")

        registry.registerSkill(skill1)
        registry.registerSkill(skill2)

        let skills = registry.listSkills()
        XCTAssertEqual(skills.count, 2)
    }

    // MARK: - Validation Tests

    func testValidateAgentWithAllSkills() {
        let skill = MockSkill(id: "required-skill")
        registry.registerSkill(skill)

        let agent = MockAgent(requiredSkills: ["required-skill"])
        let validation = registry.validateAgent(agent)

        XCTAssertTrue(validation.valid)
        XCTAssertTrue(validation.missing.isEmpty)
    }

    func testValidateAgentWithMissingSkills() {
        let agent = MockAgent(requiredSkills: ["missing-skill"])
        let validation = registry.validateAgent(agent)

        XCTAssertFalse(validation.valid)
        XCTAssertEqual(validation.missing, ["missing-skill"])
    }

    func testClearRegistry() {
        let agent = MockAgent()
        let skill = MockSkill()

        registry.registerAgent(agent)
        registry.registerSkill(skill)

        registry.clear()

        XCTAssertTrue(registry.listAgents().isEmpty)
        XCTAssertTrue(registry.listSkills().isEmpty)
    }
}

// MARK: - Mock Classes

class MockAgent: BaseAgent {
    init(id: String = "mock-agent", requiredSkills: [String] = []) {
        super.init(
            id: id,
            name: "Mock Agent",
            description: "A mock agent for testing",
            version: "1.0.0",
            requiredSkills: requiredSkills
        )
    }

    override func execute(input: AgentInput) async throws -> AgentOutput {
        return AgentOutput(
            success: true,
            data: ["result": "mock"],
            logs: ["Mock agent executed"]
        )
    }
}

class MockSkill: BaseSkill {
    init(id: String = "mock-skill") {
        super.init(
            id: id,
            name: "Mock Skill",
            description: "A mock skill for testing",
            version: "1.0.0",
            capabilities: ["test"]
        )
    }

    override func execute(input: SkillInput) async throws -> SkillOutput {
        return SkillOutput(
            success: true,
            result: "mock result",
            logs: ["Mock skill executed"]
        )
    }
}
