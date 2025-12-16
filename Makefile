# Makefile - Common development commands
# Run 'make help' to see all available commands
#
# WINDOWS USERS: Use PowerShell instead!
#   Run: .\make.ps1 help
#   See: WINDOWS.md for complete guide

# Detect OS
ifeq ($(OS),Windows_NT)
    DETECTED_OS := Windows
else
    DETECTED_OS := $(shell uname -s)
endif

# On Windows, redirect to PowerShell
ifeq ($(DETECTED_OS),Windows)
.DEFAULT_GOAL := windows-redirect
.PHONY: windows-redirect
windows-redirect:
	@echo ""
	@echo "================================================"
	@echo "  Windows Detected!"
	@echo "================================================"
	@echo ""
	@echo "Please use PowerShell instead of Make:"
	@echo ""
	@echo "  .\make.ps1 $(filter-out $@,$(MAKECMDGOALS))"
	@echo ""
	@echo "Examples:"
	@echo "  .\make.ps1 help     - Show all commands"
	@echo "  .\make.ps1 up       - Start development"
	@echo "  .\make.ps1 db-reset - Reset database"
	@echo ""
	@echo "See WINDOWS.md for complete setup guide."
	@echo ""
	@exit 1

# Catch-all for any target on Windows
%:
	@:
else
# Unix/Linux/Mac commands below

.PHONY: help
help: ## Show this help message
	@echo "Usage: make [target]"
	@echo ""
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-20s %s\n", $$1, $$2}'

# Setup
.PHONY: setup
setup: ## Initial setup - clone repos and install dependencies
	@echo "🚀 Running initial setup..."
	./manifests/scripts/git/clone-all.sh
	./manifests/scripts/git/setup-all.sh
	cp manifests/env/.env.tilt.example .env.tilt
	@echo "✅ Setup complete! Edit .env.tilt and run 'make up'"

# Tilt commands
.PHONY: up
up: ## Start development environment with Tilt
	tilt up

.PHONY: down
down: ## Stop Tilt environment
	tilt down

.PHONY: restart
restart: down up ## Restart Tilt environment

# Database commands
.PHONY: db-migrate
db-migrate: ## Run database migrations
	./manifests/scripts/db/migrate.sh

.PHONY: db-seed
db-seed: ## Seed database with initial data
	./manifests/scripts/db/seed.sh

.PHONY: db-reset
db-reset: ## Reset database (drop, create, migrate, seed)
	./manifests/scripts/db/reset.sh

.PHONY: db-wipe
db-wipe: ## Wipe all database tables
	./manifests/scripts/db/wipe.sh

.PHONY: db-generate
db-generate: ## Generate database schema/models
	./manifests/scripts/db/generate.sh

.PHONY: db-backup
db-backup: ## Backup database
	./manifests/scripts/db/download.sh

.PHONY: db-restore
db-restore: ## Restore database from backup (usage: make db-restore BACKUP=path/to/backup.sql.gz)
	./manifests/scripts/db/restore.sh $(BACKUP)

# Docker commands
.PHONY: docker-db
docker-db: ## Start only database services
	docker-compose -f manifests/docker/docker-compose.db.yml up -d

.PHONY: docker-all
docker-all: ## Start all services with Docker Compose
	docker-compose -f manifests/docker/docker-compose.yml up -d

.PHONY: docker-stop
docker-stop: ## Stop all Docker containers
	docker-compose -f manifests/docker/docker-compose.yml down
	docker-compose -f manifests/docker/docker-compose.db.yml down

.PHONY: docker-logs
docker-logs: ## View Docker logs
	docker-compose -f manifests/docker/docker-compose.yml logs -f

# Git commands
.PHONY: git-sync
git-sync: ## Pull latest changes for all services
	./manifests/scripts/git/sync-all.sh

.PHONY: git-status
git-status: ## Check git status for all services
	./manifests/scripts/git/status-all.sh

# Development commands
.PHONY: install
install: ## Install dependencies for all services
	./manifests/scripts/git/setup-all.sh

.PHONY: clean
clean: ## Clean build artifacts and dependencies
	@echo "🧹 Cleaning build artifacts..."
	find services -type d -name "node_modules" -exec rm -rf {} + 2>/dev/null || true
	find services -type d -name "dist" -exec rm -rf {} + 2>/dev/null || true
	find services -type d -name "build" -exec rm -rf {} + 2>/dev/null || true
	find services -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find services -type d -name "target" -exec rm -rf {} + 2>/dev/null || true
	@echo "✅ Clean complete!"

# Linting and testing
.PHONY: lint
lint: ## Run linters for all services
	@echo "🔍 Running linters..."
	@for service in services/*; do \
		if [ -f "$$service/package.json" ]; then \
			echo "Linting $$(basename $$service)..."; \
			cd $$service && npm run lint && cd ../..; \
		fi \
	done

.PHONY: test
test: ## Run tests for all services
	@echo "🧪 Running tests..."
	@for service in services/*; do \
		if [ -f "$$service/package.json" ]; then \
			echo "Testing $$(basename $$service)..."; \
			cd $$service && npm test && cd ../..; \
		fi \
	done

# CI/CD
.PHONY: ci-setup-github
ci-setup-github: ## Copy GitHub Actions workflow to .github/workflows/
	mkdir -p .github/workflows
	cp manifests/ci/github-actions.yml .github/workflows/ci.yml
	@echo "✅ GitHub Actions workflow copied!"

.PHONY: ci-setup-gitlab
ci-setup-gitlab: ## Copy GitLab CI config to root
	cp manifests/ci/gitlab-ci.yml .gitlab-ci.yml
	@echo "✅ GitLab CI config copied!"

endif  # End of Unix/Linux/Mac section
