import Foundation
import Logging

/// Errors that can occur during loading
public enum LoaderError: Error, LocalizedError {
    case manifestNotFound(String)
    case invalidManifest(String)
    case loadFailed(String)
    case gitCloneFailed(String)

    public var errorDescription: String? {
        switch self {
        case .manifestNotFound(let path):
            return "Manifest not found at: \(path)"
        case .invalidManifest(let reason):
            return "Invalid manifest: \(reason)"
        case .loadFailed(let reason):
            return "Failed to load: \(reason)"
        case .gitCloneFailed(let reason):
            return "Failed to clone repository: \(reason)"
        }
    }
}

/// Loader for agents and skills from various sources
public class Loader {
    private let logger: Logger
    private let fileManager: FileManager
    private let registry: Registry

    public init(
        registry: Registry = .shared,
        logger: Logger = Logger(label: "com.agentkit.loader"),
        fileManager: FileManager = .default
    ) {
        self.registry = registry
        self.logger = logger
        self.fileManager = fileManager
    }

    // MARK: - Loading from Local Filesystem

    /// Load an agent or skill from a local directory
    public func loadFromDirectory(_ path: String) throws {
        let manifestPath = (path as NSString).appendingPathComponent("manifest.json")

        guard fileManager.fileExists(atPath: manifestPath) else {
            throw LoaderError.manifestNotFound(manifestPath)
        }

        let manifest = try loadManifest(at: manifestPath)
        logger.info("Loading \(manifest.type.rawValue): \(manifest.name) (v\(manifest.version))")

        // For now, we'll store the manifest metadata
        // In a real implementation, you'd load the actual Swift module
        logger.warning("Dynamic loading not yet implemented - manifest loaded successfully")
    }

    /// Scan a directory for all agents and skills
    public func scanDirectory(_ path: String) throws -> [PackageManifest] {
        var manifests: [PackageManifest] = []

        let contents = try fileManager.contentsOfDirectory(atPath: path)
        for item in contents {
            let itemPath = (path as NSString).appendingPathComponent(item)
            var isDirectory: ObjCBool = false

            if fileManager.fileExists(atPath: itemPath, isDirectory: &isDirectory),
               isDirectory.boolValue {
                let manifestPath = (itemPath as NSString).appendingPathComponent("manifest.json")
                if fileManager.fileExists(atPath: manifestPath) {
                    if let manifest = try? loadManifest(at: manifestPath) {
                        manifests.append(manifest)
                    }
                }
            }
        }

        return manifests
    }

    // MARK: - Loading from Git

    /// Load an agent or skill from a git repository
    public func loadFromGit(url: String, destination: String? = nil) async throws {
        let destPath = destination ?? temporaryDirectory()

        logger.info("Cloning repository: \(url)")

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/git")
        process.arguments = ["clone", url, destPath]

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe

        do {
            try process.run()
            process.waitUntilExit()

            if process.terminationStatus != 0 {
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw LoaderError.gitCloneFailed(output)
            }

            try loadFromDirectory(destPath)
        } catch {
            throw LoaderError.gitCloneFailed(error.localizedDescription)
        }
    }

    // MARK: - Helpers

    private func loadManifest(at path: String) throws -> PackageManifest {
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        let decoder = JSONDecoder()

        do {
            return try decoder.decode(PackageManifest.self, from: data)
        } catch {
            throw LoaderError.invalidManifest(error.localizedDescription)
        }
    }

    private func temporaryDirectory() -> String {
        let tempDir = NSTemporaryDirectory()
        let uuid = UUID().uuidString
        return (tempDir as NSString).appendingPathComponent(uuid)
    }
}
