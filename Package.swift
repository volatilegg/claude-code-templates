// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AgentKit",
    platforms: [
        .macOS(.v13),
        .linux
    ],
    products: [
        // Library for embedding agent functionality
        .library(
            name: "AgentKit",
            targets: ["AgentKit"]
        ),
        // CLI tool for managing agents and skills
        .executable(
            name: "agent-cli",
            targets: ["AgentCLI"]
        ),
        // MCP server for Model Context Protocol
        .executable(
            name: "mcp-server",
            targets: ["MCPServer"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.3.0"),
        .package(url: "https://github.com/apple/swift-log", from: "1.5.0"),
    ],
    targets: [
        // Core library
        .target(
            name: "AgentKit",
            dependencies: [
                .product(name: "Logging", package: "swift-log"),
            ],
            path: "Sources/AgentKit"
        ),

        // CLI executable
        .executableTarget(
            name: "AgentCLI",
            dependencies: [
                "AgentKit",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "Logging", package: "swift-log"),
            ],
            path: "Sources/AgentCLI"
        ),

        // MCP Server executable
        .executableTarget(
            name: "MCPServer",
            dependencies: [
                "AgentKit",
                .product(name: "Logging", package: "swift-log"),
            ],
            path: "Sources/MCPServer"
        ),

        // Tests
        .testTarget(
            name: "AgentKitTests",
            dependencies: ["AgentKit"],
            path: "Tests/AgentKitTests"
        ),
    ]
)
