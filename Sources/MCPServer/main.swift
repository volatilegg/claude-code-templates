import Foundation
import AgentKit
import Logging

/// JSON-RPC 2.0 Request
struct JSONRPCRequest: Codable {
    let jsonrpc: String
    let id: Int?
    let method: String
    let params: [String: AnyCodable]?
}

/// JSON-RPC 2.0 Response
struct JSONRPCResponse: Codable {
    let jsonrpc: String
    let id: Int?
    let result: AnyCodable?
    let error: JSONRPCError?

    init(id: Int?, result: AnyCodable) {
        self.jsonrpc = "2.0"
        self.id = id
        self.result = result
        self.error = nil
    }

    init(id: Int?, error: JSONRPCError) {
        self.jsonrpc = "2.0"
        self.id = id
        self.result = nil
        self.error = error
    }
}

/// JSON-RPC Error
struct JSONRPCError: Codable {
    let code: Int
    let message: String
    let data: AnyCodable?
}

/// Type-erased Codable wrapper
struct AnyCodable: Codable {
    let value: Any

    init(_ value: Any) {
        self.value = value
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let string = try? container.decode(String.self) {
            value = string
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let array = try? container.decode([AnyCodable].self) {
            value = array.map { $0.value }
        } else if let dict = try? container.decode([String: AnyCodable].self) {
            value = dict.mapValues { $0.value }
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unsupported type")
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()

        switch value {
        case let string as String:
            try container.encode(string)
        case let int as Int:
            try container.encode(int)
        case let double as Double:
            try container.encode(double)
        case let bool as Bool:
            try container.encode(bool)
        case let array as [Any]:
            try container.encode(array.map { AnyCodable($0) })
        case let dict as [String: Any]:
            try container.encode(dict.mapValues { AnyCodable($0) })
        default:
            throw EncodingError.invalidValue(
                value,
                EncodingError.Context(codingPath: [], debugDescription: "Unsupported type")
            )
        }
    }
}

/// MCP Server for exposing agents and skills
class MCPServer {
    private let registry = Registry.shared
    private let executor = Executor()
    private let logger = Logger(label: "com.agentkit.mcp")
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    func start() {
        logger.info("MCP Server starting...")

        // Read from stdin, write to stdout
        while let line = readLine() {
            handleRequest(line)
        }
    }

    private func handleRequest(_ line: String) {
        guard let data = line.data(using: .utf8) else {
            sendError(id: nil, code: -32700, message: "Parse error")
            return
        }

        do {
            let request = try decoder.decode(JSONRPCRequest.self, from: data)
            Task {
                await processRequest(request)
            }
        } catch {
            sendError(id: nil, code: -32700, message: "Parse error: \(error.localizedDescription)")
        }
    }

    private func processRequest(_ request: JSONRPCRequest) async {
        switch request.method {
        case "initialize":
            handleInitialize(request)
        case "tools/list":
            handleListTools(request)
        case "tools/call":
            await handleCallTool(request)
        case "resources/list":
            handleListResources(request)
        default:
            sendError(id: request.id, code: -32601, message: "Method not found")
        }
    }

    // MARK: - Method Handlers

    private func handleInitialize(_ request: JSONRPCRequest) {
        let result: [String: Any] = [
            "protocolVersion": "2024-11-05",
            "capabilities": [
                "tools": [:],
                "resources": [:]
            ],
            "serverInfo": [
                "name": "AgentKit MCP Server",
                "version": "1.0.0"
            ]
        ]
        sendResponse(id: request.id, result: result)
    }

    private func handleListTools(_ request: JSONRPCRequest) {
        var tools: [[String: Any]] = []

        // Add agents as tools
        for agent in registry.listAgents() {
            tools.append([
                "name": "agent_\(agent.id)",
                "description": agent.description,
                "inputSchema": [
                    "type": "object",
                    "properties": [
                        "parameters": [
                            "type": "object",
                            "description": "Parameters for the agent"
                        ]
                    ]
                ]
            ])
        }

        // Add skills as tools
        for skill in registry.listSkills() {
            tools.append([
                "name": "skill_\(skill.id)",
                "description": skill.description,
                "inputSchema": [
                    "type": "object",
                    "properties": [
                        "action": [
                            "type": "string",
                            "description": "Action to perform"
                        ],
                        "parameters": [
                            "type": "object",
                            "description": "Parameters for the skill"
                        ]
                    ],
                    "required": ["action"]
                ]
            ])
        }

        sendResponse(id: request.id, result: ["tools": tools])
    }

    private func handleCallTool(_ request: JSONRPCRequest) async {
        guard let params = request.params,
              let name = params["name"]?.value as? String,
              let arguments = params["arguments"]?.value as? [String: Any] else {
            sendError(id: request.id, code: -32602, message: "Invalid params")
            return
        }

        if name.hasPrefix("agent_") {
            let agentId = String(name.dropFirst(6))
            await handleAgentCall(request, agentId: agentId, arguments: arguments)
        } else if name.hasPrefix("skill_") {
            let skillId = String(name.dropFirst(6))
            await handleSkillCall(request, skillId: skillId, arguments: arguments)
        } else {
            sendError(id: request.id, code: -32602, message: "Unknown tool: \(name)")
        }
    }

    private func handleAgentCall(_ request: JSONRPCRequest, agentId: String, arguments: [String: Any]) async {
        let parameters = arguments["parameters"] as? [String: Any] ?? [:]

        do {
            let output = try await executor.executeAgent(id: agentId, parameters: parameters)
            let result: [String: Any] = [
                "content": [
                    [
                        "type": "text",
                        "text": formatAgentOutput(output)
                    ]
                ]
            ]
            sendResponse(id: request.id, result: result)
        } catch {
            sendError(id: request.id, code: -32000, message: "Execution error: \(error.localizedDescription)")
        }
    }

    private func handleSkillCall(_ request: JSONRPCRequest, skillId: String, arguments: [String: Any]) async {
        guard let action = arguments["action"] as? String else {
            sendError(id: request.id, code: -32602, message: "Missing required parameter: action")
            return
        }

        let parameters = arguments["parameters"] as? [String: Any] ?? [:]

        do {
            let output = try await executor.executeSkill(id: skillId, action: action, parameters: parameters)
            let result: [String: Any] = [
                "content": [
                    [
                        "type": "text",
                        "text": formatSkillOutput(output)
                    ]
                ]
            ]
            sendResponse(id: request.id, result: result)
        } catch {
            sendError(id: request.id, code: -32000, message: "Execution error: \(error.localizedDescription)")
        }
    }

    private func handleListResources(_ request: JSONRPCRequest) {
        // Resources could be used to expose agent/skill metadata
        var resources: [[String: Any]] = []

        for agent in registry.listAgents() {
            resources.append([
                "uri": "agent://\(agent.id)",
                "name": agent.name,
                "description": agent.description,
                "mimeType": "application/json"
            ])
        }

        for skill in registry.listSkills() {
            resources.append([
                "uri": "skill://\(skill.id)",
                "name": skill.name,
                "description": skill.description,
                "mimeType": "application/json"
            ])
        }

        sendResponse(id: request.id, result: ["resources": resources])
    }

    // MARK: - Helpers

    private func formatAgentOutput(_ output: AgentOutput) -> String {
        var text = "Status: \(output.success ? "Success" : "Failed")\n"

        if !output.logs.isEmpty {
            text += "\nLogs:\n"
            text += output.logs.joined(separator: "\n")
        }

        if !output.errors.isEmpty {
            text += "\nErrors:\n"
            text += output.errors.joined(separator: "\n")
        }

        if !output.data.isEmpty {
            text += "\nData:\n"
            for (key, value) in output.data {
                text += "  \(key): \(value)\n"
            }
        }

        return text
    }

    private func formatSkillOutput(_ output: SkillOutput) -> String {
        var text = "Status: \(output.success ? "Success" : "Failed")\n"

        if let result = output.result {
            text += "\nResult: \(result)\n"
        }

        if !output.logs.isEmpty {
            text += "\nLogs:\n"
            text += output.logs.joined(separator: "\n")
        }

        if !output.errors.isEmpty {
            text += "\nErrors:\n"
            text += output.errors.joined(separator: "\n")
        }

        return text
    }

    private func sendResponse(id: Int?, result: Any) {
        let response = JSONRPCResponse(id: id, result: AnyCodable(result))
        sendJSON(response)
    }

    private func sendError(id: Int?, code: Int, message: String) {
        let error = JSONRPCError(code: code, message: message, data: nil)
        let response = JSONRPCResponse(id: id, error: error)
        sendJSON(response)
    }

    private func sendJSON(_ value: Codable) {
        do {
            let data = try encoder.encode(value)
            if let json = String(data: data, encoding: .utf8) {
                print(json)
                fflush(stdout)
            }
        } catch {
            logger.error("Failed to encode response: \(error.localizedDescription)")
        }
    }
}

// MARK: - Main Entry Point

@main
struct MCPServerMain {
    static func main() async {
        let server = MCPServer()
        server.start()
    }
}
