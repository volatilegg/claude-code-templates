.PHONY: build test clean install uninstall release help

# Default configuration
PREFIX ?= /usr/local
BINDIR = $(PREFIX)/bin
BUILD_CONFIG ?= release

help:
	@echo "AgentKit Makefile"
	@echo ""
	@echo "Available targets:"
	@echo "  build      - Build the project"
	@echo "  test       - Run tests"
	@echo "  clean      - Clean build artifacts"
	@echo "  install    - Install binaries to $(BINDIR)"
	@echo "  uninstall  - Remove installed binaries"
	@echo "  release    - Build release version"
	@echo "  help       - Show this help message"
	@echo ""
	@echo "Configuration:"
	@echo "  PREFIX=$(PREFIX)"
	@echo "  BINDIR=$(BINDIR)"

build:
	@echo "Building AgentKit..."
	swift build -c debug

release:
	@echo "Building AgentKit (release)..."
	swift build -c release

test:
	@echo "Running tests..."
	swift test

clean:
	@echo "Cleaning build artifacts..."
	swift package clean
	rm -rf .build

install: release
	@echo "Installing to $(BINDIR)..."
	@mkdir -p $(BINDIR)
	@cp .build/release/agent-cli $(BINDIR)/agent-cli
	@cp .build/release/mcp-server $(BINDIR)/mcp-server
	@chmod +x $(BINDIR)/agent-cli
	@chmod +x $(BINDIR)/mcp-server
	@echo "✓ Installed agent-cli to $(BINDIR)/agent-cli"
	@echo "✓ Installed mcp-server to $(BINDIR)/mcp-server"
	@echo ""
	@echo "To use AgentKit, ensure $(BINDIR) is in your PATH"

uninstall:
	@echo "Uninstalling from $(BINDIR)..."
	@rm -f $(BINDIR)/agent-cli
	@rm -f $(BINDIR)/mcp-server
	@echo "✓ Uninstalled AgentKit"

# Development helpers
dev-build:
	@swift build -c debug

dev-test:
	@swift test --parallel

dev-watch:
	@echo "Watching for changes..."
	@while true; do \
		swift build -c debug; \
		inotifywait -e modify -r Sources/ Tests/; \
	done

# Example operations
example-install-skills:
	@echo "Installing example skills..."
	@./build/debug/agent-cli install Examples/FileReaderSkill
	@./build/debug/agent-cli install Examples/DataProcessorSkill

example-install-agents:
	@echo "Installing example agents..."
	@./build/debug/agent-cli install Examples/DataAnalyzerAgent

example-run:
	@echo "Running example agent..."
	@./build/debug/agent-cli run data-analyzer --type agent \
		--params '{"filePath":"Examples/sample-data.csv","analyzeColumn":"salary"}'
