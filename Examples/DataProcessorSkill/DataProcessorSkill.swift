import Foundation
import AgentKit

/// Example skill for processing data
class DataProcessorSkill: BaseSkill {
    init() {
        super.init(
            id: "data-processor",
            name: "Data Processor Skill",
            description: "A skill for processing and transforming data",
            version: "1.0.0",
            capabilities: ["parse-json", "parse-csv", "transform", "aggregate"]
        )
    }

    override func execute(input: SkillInput) async throws -> SkillOutput {
        switch input.action {
        case "parse-json":
            return try await parseJSON(input: input)
        case "parse-csv":
            return try await parseCSV(input: input)
        case "transform":
            return try await transformData(input: input)
        case "aggregate":
            return try await aggregateData(input: input)
        default:
            return SkillOutput(
                success: false,
                errors: ["Unknown action: \(input.action)"]
            )
        }
    }

    private func parseJSON(input: SkillInput) async throws -> SkillOutput {
        guard let jsonString = input.parameters["data"] as? String else {
            return SkillOutput(
                success: false,
                errors: ["Missing required parameter: data"]
            )
        }

        guard let data = jsonString.data(using: .utf8) else {
            return SkillOutput(
                success: false,
                errors: ["Invalid UTF-8 string"]
            )
        }

        do {
            let json = try JSONSerialization.jsonObject(with: data)
            return SkillOutput(
                success: true,
                result: json,
                logs: ["Successfully parsed JSON"]
            )
        } catch {
            return SkillOutput(
                success: false,
                errors: ["Failed to parse JSON: \(error.localizedDescription)"]
            )
        }
    }

    private func parseCSV(input: SkillInput) async throws -> SkillOutput {
        guard let csvString = input.parameters["data"] as? String else {
            return SkillOutput(
                success: false,
                errors: ["Missing required parameter: data"]
            )
        }

        let delimiter = input.parameters["delimiter"] as? String ?? ","
        let hasHeader = input.parameters["hasHeader"] as? Bool ?? true

        let lines = csvString.components(separatedBy: .newlines).filter { !$0.isEmpty }
        var result: [[String: String]] = []

        guard !lines.isEmpty else {
            return SkillOutput(
                success: true,
                result: result,
                logs: ["Empty CSV data"]
            )
        }

        var headers: [String] = []
        let startIndex: Int

        if hasHeader {
            headers = lines[0].components(separatedBy: delimiter)
            startIndex = 1
        } else {
            let firstLine = lines[0].components(separatedBy: delimiter)
            headers = (0..<firstLine.count).map { "column_\($0)" }
            startIndex = 0
        }

        for i in startIndex..<lines.count {
            let values = lines[i].components(separatedBy: delimiter)
            var row: [String: String] = [:]

            for (index, value) in values.enumerated() {
                if index < headers.count {
                    row[headers[index]] = value.trimmingCharacters(in: .whitespaces)
                }
            }

            result.append(row)
        }

        return SkillOutput(
            success: true,
            result: result,
            logs: ["Parsed \(result.count) rows from CSV"]
        )
    }

    private func transformData(input: SkillInput) async throws -> SkillOutput {
        guard let data = input.parameters["data"] as? [[String: Any]] else {
            return SkillOutput(
                success: false,
                errors: ["Missing or invalid parameter: data (expected array of dictionaries)"]
            )
        }

        guard let operation = input.parameters["operation"] as? String else {
            return SkillOutput(
                success: false,
                errors: ["Missing required parameter: operation"]
            )
        }

        switch operation {
        case "filter":
            guard let key = input.parameters["key"] as? String,
                  let value = input.parameters["value"] else {
                return SkillOutput(
                    success: false,
                    errors: ["Filter operation requires 'key' and 'value' parameters"]
                )
            }

            let filtered = data.filter { row in
                if let rowValue = row[key] as? String {
                    return rowValue == value
                }
                return false
            }

            return SkillOutput(
                success: true,
                result: filtered,
                logs: ["Filtered to \(filtered.count) rows"]
            )

        case "map":
            guard let key = input.parameters["key"] as? String else {
                return SkillOutput(
                    success: false,
                    errors: ["Map operation requires 'key' parameter"]
                )
            }

            let mapped = data.compactMap { $0[key] }

            return SkillOutput(
                success: true,
                result: mapped,
                logs: ["Mapped \(mapped.count) values"]
            )

        default:
            return SkillOutput(
                success: false,
                errors: ["Unknown operation: \(operation)"]
            )
        }
    }

    private func aggregateData(input: SkillInput) async throws -> SkillOutput {
        guard let data = input.parameters["data"] as? [[String: Any]] else {
            return SkillOutput(
                success: false,
                errors: ["Missing or invalid parameter: data"]
            )
        }

        guard let operation = input.parameters["operation"] as? String else {
            return SkillOutput(
                success: false,
                errors: ["Missing required parameter: operation"]
            )
        }

        switch operation {
        case "count":
            return SkillOutput(
                success: true,
                result: data.count,
                logs: ["Counted \(data.count) items"]
            )

        case "sum":
            guard let key = input.parameters["key"] as? String else {
                return SkillOutput(
                    success: false,
                    errors: ["Sum operation requires 'key' parameter"]
                )
            }

            let sum = data.compactMap { row -> Double? in
                if let value = row[key] as? Double {
                    return value
                } else if let value = row[key] as? Int {
                    return Double(value)
                }
                return nil
            }.reduce(0, +)

            return SkillOutput(
                success: true,
                result: sum,
                logs: ["Sum of \(key): \(sum)"]
            )

        case "average":
            guard let key = input.parameters["key"] as? String else {
                return SkillOutput(
                    success: false,
                    errors: ["Average operation requires 'key' parameter"]
                )
            }

            let values = data.compactMap { row -> Double? in
                if let value = row[key] as? Double {
                    return value
                } else if let value = row[key] as? Int {
                    return Double(value)
                }
                return nil
            }

            guard !values.isEmpty else {
                return SkillOutput(
                    success: false,
                    errors: ["No numeric values found for key: \(key)"]
                )
            }

            let average = values.reduce(0, +) / Double(values.count)

            return SkillOutput(
                success: true,
                result: average,
                logs: ["Average of \(key): \(average)"]
            )

        default:
            return SkillOutput(
                success: false,
                errors: ["Unknown operation: \(operation)"]
            )
        }
    }
}
