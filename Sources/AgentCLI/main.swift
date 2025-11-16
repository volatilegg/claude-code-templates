import ArgumentParser
import AgentKit
import Foundation
import Logging

@main
struct AgentCLI: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "agent-cli",
        abstract: "A command-line tool for managing agents and skills",
        version: "1.0.0",
        subcommands: [
            List.self,
            Install.self,
            Uninstall.self,
            Run.self,
            Info.self
        ]
    )
}

// MARK: - List Command

extension AgentCLI {
    struct List: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "List installed agents and skills"
        )

        @Option(name: .shortAndLong, help: "Filter by type (agent/skill)")
        var type: String?

        @Flag(name: .shortAndLong, help: "Show verbose information")
        var verbose = false

        func run() throws {
            let registry = Registry.shared

            switch type?.lowercased() {
            case "agent":
                listAgents(registry.listAgents())
            case "skill":
                listSkills(registry.listSkills())
            case nil:
                print("=== Agents ===")
                listAgents(registry.listAgents())
                print("\n=== Skills ===")
                listSkills(registry.listSkills())
            default:
                throw ValidationError("Invalid type. Use 'agent' or 'skill'")
            }
        }

        private func listAgents(_ agents: [Agent]) {
            if agents.isEmpty {
                print("No agents installed")
                return
            }

            for agent in agents {
                print("• \(agent.name) (\(agent.id)) - v\(agent.version)")
                if verbose {
                    print("  \(agent.description)")
                    if !agent.requiredSkills.isEmpty {
                        print("  Required skills: \(agent.requiredSkills.joined(separator: ", "))")
                    }
                }
            }
        }

        private func listSkills(_ skills: [Skill]) {
            if skills.isEmpty {
                print("No skills installed")
                return
            }

            for skill in skills {
                print("• \(skill.name) (\(skill.id)) - v\(skill.version)")
                if verbose {
                    print("  \(skill.description)")
                    if !skill.capabilities.isEmpty {
                        print("  Capabilities: \(skill.capabilities.joined(separator: ", "))")
                    }
                }
            }
        }
    }
}

// MARK: - Install Command

extension AgentCLI {
    struct Install: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Install an agent or skill"
        )

        @Argument(help: "Path or Git URL to install from")
        var source: String

        @Flag(name: .shortAndLong, help: "Verbose output")
        var verbose = false

        func run() async throws {
            let logger = Logger(label: "agent-cli.install")
            let loader = Loader(logger: logger)

            print("Installing from: \(source)")

            // Check if it's a Git URL
            if source.hasPrefix("http://") || source.hasPrefix("https://") || source.hasPrefix("git@") {
                try await loader.loadFromGit(url: source)
                print("✓ Successfully installed from Git repository")
            } else {
                // Local filesystem
                let path = (source as NSString).expandingTildeInPath
                try loader.loadFromDirectory(path)
                print("✓ Successfully installed from \(path)")
            }
        }
    }
}

// MARK: - Uninstall Command

extension AgentCLI {
    struct Uninstall: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Uninstall an agent or skill"
        )

        @Argument(help: "ID of the agent or skill to uninstall")
        var id: String

        @Option(name: .shortAndLong, help: "Type (agent/skill)")
        var type: String

        func run() throws {
            let registry = Registry.shared

            switch type.lowercased() {
            case "agent":
                registry.unregisterAgent(id)
                print("✓ Uninstalled agent: \(id)")
            case "skill":
                registry.unregisterSkill(id)
                print("✓ Uninstalled skill: \(id)")
            default:
                throw ValidationError("Invalid type. Use 'agent' or 'skill'")
            }
        }
    }
}

// MARK: - Run Command

extension AgentCLI {
    struct Run: AsyncParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Run an agent or skill"
        )

        @Argument(help: "ID of the agent or skill to run")
        var id: String

        @Option(name: .shortAndLong, help: "Type (agent/skill)")
        var type: String

        @Option(name: .long, help: "Action to perform (for skills)")
        var action: String?

        @Option(name: .shortAndLong, help: "JSON parameters")
        var params: String?

        func run() async throws {
            let executor = Executor()

            var parameters: [String: Any] = [:]
            if let params = params, let data = params.data(using: .utf8) {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    parameters = json
                }
            }

            switch type.lowercased() {
            case "agent":
                let output = try await executor.executeAgent(id: id, parameters: parameters)
                printAgentOutput(output)
            case "skill":
                guard let action = action else {
                    throw ValidationError("Action is required for skills (use --action)")
                }
                let output = try await executor.executeSkill(id: id, action: action, parameters: parameters)
                printSkillOutput(output)
            default:
                throw ValidationError("Invalid type. Use 'agent' or 'skill'")
            }
        }

        private func printAgentOutput(_ output: AgentOutput) {
            if output.success {
                print("✓ Agent executed successfully")
            } else {
                print("✗ Agent execution failed")
            }

            if !output.logs.isEmpty {
                print("\nLogs:")
                for log in output.logs {
                    print("  \(log)")
                }
            }

            if !output.errors.isEmpty {
                print("\nErrors:")
                for error in output.errors {
                    print("  \(error)")
                }
            }

            if !output.data.isEmpty {
                print("\nData:")
                for (key, value) in output.data {
                    print("  \(key): \(value)")
                }
            }
        }

        private func printSkillOutput(_ output: SkillOutput) {
            if output.success {
                print("✓ Skill executed successfully")
            } else {
                print("✗ Skill execution failed")
            }

            if let result = output.result {
                print("\nResult: \(result)")
            }

            if !output.logs.isEmpty {
                print("\nLogs:")
                for log in output.logs {
                    print("  \(log)")
                }
            }

            if !output.errors.isEmpty {
                print("\nErrors:")
                for error in output.errors {
                    print("  \(error)")
                }
            }
        }
    }
}

// MARK: - Info Command

extension AgentCLI {
    struct Info: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Show detailed information about an agent or skill"
        )

        @Argument(help: "ID of the agent or skill")
        var id: String

        @Option(name: .shortAndLong, help: "Type (agent/skill)")
        var type: String

        func run() throws {
            let registry = Registry.shared

            switch type.lowercased() {
            case "agent":
                guard let agent = registry.getAgent(id) else {
                    throw ValidationError("Agent not found: \(id)")
                }
                printAgentInfo(agent)
            case "skill":
                guard let skill = registry.getSkill(id) else {
                    throw ValidationError("Skill not found: \(id)")
                }
                printSkillInfo(skill)
            default:
                throw ValidationError("Invalid type. Use 'agent' or 'skill'")
            }
        }

        private func printAgentInfo(_ agent: Agent) {
            print("Agent Information")
            print("=================")
            print("ID: \(agent.id)")
            print("Name: \(agent.name)")
            print("Version: \(agent.version)")
            print("Description: \(agent.description)")
            if !agent.requiredSkills.isEmpty {
                print("Required Skills:")
                for skill in agent.requiredSkills {
                    print("  • \(skill)")
                }
            }
        }

        private func printSkillInfo(_ skill: Skill) {
            print("Skill Information")
            print("=================")
            print("ID: \(skill.id)")
            print("Name: \(skill.name)")
            print("Version: \(skill.version)")
            print("Description: \(skill.description)")
            if !skill.capabilities.isEmpty {
                print("Capabilities:")
                for capability in skill.capabilities {
                    print("  • \(capability)")
                }
            }
        }
    }
}
