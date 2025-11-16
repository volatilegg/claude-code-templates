import Foundation
import AgentKit

/// Example skill for reading files
class FileReaderSkill: BaseSkill {
    init() {
        super.init(
            id: "file-reader",
            name: "File Reader Skill",
            description: "A skill for reading and searching files",
            version: "1.0.0",
            capabilities: ["read", "search", "list"]
        )
    }

    override func execute(input: SkillInput) async throws -> SkillOutput {
        guard input.context.permissions.canReadFiles else {
            return SkillOutput(
                success: false,
                errors: ["Permission denied: canReadFiles is false"]
            )
        }

        switch input.action {
        case "read":
            return try await readFile(input: input)
        case "search":
            return try await searchInFile(input: input)
        case "list":
            return try await listDirectory(input: input)
        default:
            return SkillOutput(
                success: false,
                errors: ["Unknown action: \(input.action)"]
            )
        }
    }

    private func readFile(input: SkillInput) async throws -> SkillOutput {
        guard let path = input.parameters["path"] as? String else {
            return SkillOutput(
                success: false,
                errors: ["Missing required parameter: path"]
            )
        }

        let fullPath = expandPath(path, workingDirectory: input.context.workingDirectory)

        do {
            let content = try String(contentsOfFile: fullPath, encoding: .utf8)
            return SkillOutput(
                success: true,
                result: content,
                logs: ["Read file: \(fullPath)"]
            )
        } catch {
            return SkillOutput(
                success: false,
                errors: ["Failed to read file: \(error.localizedDescription)"]
            )
        }
    }

    private func searchInFile(input: SkillInput) async throws -> SkillOutput {
        guard let path = input.parameters["path"] as? String,
              let pattern = input.parameters["pattern"] as? String else {
            return SkillOutput(
                success: false,
                errors: ["Missing required parameters: path and pattern"]
            )
        }

        let fullPath = expandPath(path, workingDirectory: input.context.workingDirectory)

        do {
            let content = try String(contentsOfFile: fullPath, encoding: .utf8)
            let lines = content.components(separatedBy: .newlines)
            var matches: [(lineNumber: Int, line: String)] = []

            for (index, line) in lines.enumerated() {
                if line.contains(pattern) {
                    matches.append((lineNumber: index + 1, line: line))
                }
            }

            return SkillOutput(
                success: true,
                result: matches,
                logs: ["Found \(matches.count) matches in \(fullPath)"]
            )
        } catch {
            return SkillOutput(
                success: false,
                errors: ["Failed to search file: \(error.localizedDescription)"]
            )
        }
    }

    private func listDirectory(input: SkillInput) async throws -> SkillOutput {
        guard let path = input.parameters["path"] as? String else {
            return SkillOutput(
                success: false,
                errors: ["Missing required parameter: path"]
            )
        }

        let fullPath = expandPath(path, workingDirectory: input.context.workingDirectory)

        do {
            let fileManager = FileManager.default
            let contents = try fileManager.contentsOfDirectory(atPath: fullPath)
            return SkillOutput(
                success: true,
                result: contents,
                logs: ["Listed \(contents.count) items in \(fullPath)"]
            )
        } catch {
            return SkillOutput(
                success: false,
                errors: ["Failed to list directory: \(error.localizedDescription)"]
            )
        }
    }

    private func expandPath(_ path: String, workingDirectory: String) -> String {
        if path.hasPrefix("/") {
            return path
        } else if path.hasPrefix("~") {
            return (path as NSString).expandingTildeInPath
        } else {
            return (workingDirectory as NSString).appendingPathComponent(path)
        }
    }
}
