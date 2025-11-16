import Foundation
import AgentKit

/// Example agent that analyzes CSV data
class DataAnalyzerAgent: BaseAgent {
    private let executor: Executor

    init(executor: Executor = Executor()) {
        self.executor = executor
        super.init(
            id: "data-analyzer",
            name: "Data Analyzer Agent",
            description: "An agent that reads CSV files and performs analysis",
            version: "1.0.0",
            requiredSkills: ["file-reader", "data-processor"]
        )
    }

    override func execute(input: AgentInput) async throws -> AgentOutput {
        var logs: [String] = []
        var data: [String: Any] = [:]

        // Get the file path from parameters
        guard let filePath = input.parameters["filePath"] as? String else {
            return AgentOutput(
                success: false,
                errors: ["Missing required parameter: filePath"]
            )
        }

        logs.append("Starting analysis of file: \(filePath)")

        // Step 1: Read the file
        let readOutput = try await executor.executeSkill(
            id: "file-reader",
            action: "read",
            parameters: ["path": filePath],
            context: SkillContext(
                workingDirectory: input.context.workingDirectory,
                environment: input.context.environment,
                permissions: .default
            )
        )

        guard readOutput.success, let content = readOutput.result as? String else {
            return AgentOutput(
                success: false,
                logs: logs,
                errors: ["Failed to read file"] + readOutput.errors
            )
        }

        logs.append("File read successfully")

        // Step 2: Parse CSV
        let parseOutput = try await executor.executeSkill(
            id: "data-processor",
            action: "parse-csv",
            parameters: [
                "data": content,
                "hasHeader": true
            ]
        )

        guard parseOutput.success, let csvData = parseOutput.result as? [[String: String]] else {
            return AgentOutput(
                success: false,
                logs: logs,
                errors: ["Failed to parse CSV"] + parseOutput.errors
            )
        }

        logs.append("CSV parsed: \(csvData.count) rows")
        data["rowCount"] = csvData.count

        // Step 3: Perform analysis based on parameters
        if let analyzeColumn = input.parameters["analyzeColumn"] as? String {
            logs.append("Analyzing column: \(analyzeColumn)")

            // Convert to proper format for data processor
            let processableData = csvData.map { row -> [String: Any] in
                var converted: [String: Any] = [:]
                for (key, value) in row {
                    if let doubleValue = Double(value) {
                        converted[key] = doubleValue
                    } else {
                        converted[key] = value
                    }
                }
                return converted
            }

            // Calculate average if it's a numeric column
            let avgOutput = try await executor.executeSkill(
                id: "data-processor",
                action: "aggregate",
                parameters: [
                    "data": processableData,
                    "operation": "average",
                    "key": analyzeColumn
                ]
            )

            if avgOutput.success, let average = avgOutput.result as? Double {
                logs.append("Average of \(analyzeColumn): \(average)")
                data["average_\(analyzeColumn)"] = average
            }

            // Calculate sum
            let sumOutput = try await executor.executeSkill(
                id: "data-processor",
                action: "aggregate",
                parameters: [
                    "data": processableData,
                    "operation": "sum",
                    "key": analyzeColumn
                ]
            )

            if sumOutput.success, let sum = sumOutput.result as? Double {
                logs.append("Sum of \(analyzeColumn): \(sum)")
                data["sum_\(analyzeColumn)"] = sum
            }
        }

        // Step 4: Filter data if requested
        if let filterKey = input.parameters["filterKey"] as? String,
           let filterValue = input.parameters["filterValue"] as? String {
            logs.append("Filtering by \(filterKey) = \(filterValue)")

            let processableData = csvData.map { $0 as [String: Any] }

            let filterOutput = try await executor.executeSkill(
                id: "data-processor",
                action: "transform",
                parameters: [
                    "data": processableData,
                    "operation": "filter",
                    "key": filterKey,
                    "value": filterValue
                ]
            )

            if filterOutput.success, let filtered = filterOutput.result as? [[String: Any]] {
                logs.append("Filtered to \(filtered.count) rows")
                data["filteredCount"] = filtered.count
            }
        }

        return AgentOutput(
            success: true,
            data: data,
            logs: logs
        )
    }
}
