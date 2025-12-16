#!/bin/bash
# setup.sh - Interactive setup script for new projects

set -e

echo "╔════════════════════════════════════════════╗"
echo "║  Project Setup - Manifests Configuration   ║"
echo "╚════════════════════════════════════════════╝"
echo ""

# Function to prompt for input with default value
prompt_with_default() {
    local prompt="$1"
    local default="$2"
    local varname="$3"
    
    read -p "$prompt [$default]: " value
    value="${value:-$default}"
    eval "$varname='$value'"
}

# Get project information
echo "📝 Project Information"
echo "────────────────────────────────────────────"
prompt_with_default "Project name" "my-project" PROJECT_NAME
prompt_with_default "Project namespace/organization" "mycompany" PROJECT_NAMESPACE
prompt_with_default "Git organization URL" "github.com/$PROJECT_NAMESPACE" GIT_ORG

echo ""
echo "🔧 Services Configuration"
echo "────────────────────────────────────────────"
prompt_with_default "Services (space-separated)" "api worker frontend" SERVICES

echo ""
echo "💾 Database Configuration"
echo "────────────────────────────────────────────"
prompt_with_default "Database name" "${PROJECT_NAME}_db" DB_NAME
prompt_with_default "Database user" "postgres" DB_USER
prompt_with_default "Database password" "postgres" DB_PASSWORD
prompt_with_default "Database port" "5432" DB_PORT

echo ""
echo "🌐 Service Ports"
echo "────────────────────────────────────────────"
prompt_with_default "API port" "8080" API_PORT
prompt_with_default "Frontend port" "3000" FRONTEND_PORT
prompt_with_default "Worker port" "8081" WORKER_PORT

echo ""
echo "🐳 Docker Configuration"
echo "────────────────────────────────────────────"
prompt_with_default "Docker registry" "docker.io/$PROJECT_NAMESPACE" DOCKER_REGISTRY

echo ""
echo "📦 Generating configuration files..."

# Update project.config
cat > manifests/config/project.config << EOF
# Project Configuration
# Edit this file when moving to a new project

PROJECT_NAME=$PROJECT_NAME
PROJECT_NAMESPACE=$PROJECT_NAMESPACE

# Services (space-separated list)
SERVICES="$SERVICES"

# Database Configuration
DB_NAME=$DB_NAME
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
DB_HOST=localhost
DB_PORT=$DB_PORT
DB_DOCKER_IMAGE=postgres:15-alpine

# Git Repositories
GIT_ORG=$GIT_ORG
GIT_BASE_URL=https://$GIT_ORG

# Docker Registry
DOCKER_REGISTRY=$DOCKER_REGISTRY

# Ports
API_PORT=$API_PORT
WORKER_PORT=$WORKER_PORT
FRONTEND_PORT=$FRONTEND_PORT

# Development
HOT_RELOAD=true
DEBUG_MODE=true

# Tilt
TILT_ANALYTICS=false
TILT_UPDATE_MODE=auto

# CI/CD
CI_REGISTRY=$DOCKER_REGISTRY
CI_DEFAULT_BRANCH=main
EOF

# Copy environment template
if [ ! -f ".env.tilt" ]; then
    cp manifests/env/.env.tilt.example .env.tilt
    
    # Update .env.tilt with values
    sed -i.bak "s/PROJECT_NAME=.*/PROJECT_NAME=$PROJECT_NAME/" .env.tilt
    sed -i.bak "s/PROJECT_NAMESPACE=.*/PROJECT_NAMESPACE=$PROJECT_NAMESPACE/" .env.tilt
    sed -i.bak "s/DB_NAME=.*/DB_NAME=$DB_NAME/" .env.tilt
    sed -i.bak "s/DB_PORT=.*/DB_PORT=$DB_PORT/" .env.tilt
    sed -i.bak "s/API_PORT=.*/API_PORT=$API_PORT/" .env.tilt
    sed -i.bak "s/FRONTEND_PORT=.*/FRONTEND_PORT=$FRONTEND_PORT/" .env.tilt
    rm .env.tilt.bak 2>/dev/null || true
    
    echo "✅ Created .env.tilt"
fi

# Create .gitignore if it doesn't exist
if [ ! -f ".gitignore" ]; then
    cat > .gitignore << 'EOF'
# Environment files
.env
.env.local
.env.*.local
.env.tilt

# Dependencies
node_modules/
vendor/
__pycache__/
*.pyc
target/

# Build outputs
dist/
build/
*.log

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Database
*.sql
*.db
manifests/scripts/db/backups/

# Temporary files
tmp/
temp/
*.tmp
EOF
    echo "✅ Created .gitignore"
fi

# Make scripts executable
chmod +x manifests/scripts/db/*.sh
chmod +x manifests/scripts/git/*.sh
chmod +x manifests/tilt/*.sh

echo ""
echo "✅ Configuration complete!"
echo ""
echo "📋 Next steps:"
echo "   1. Clone repositories: make setup"
echo "   2. Review and update .env.tilt"
echo "   3. Start development: make up"
echo ""
echo "📚 Useful commands:"
echo "   make help          - Show all available commands"
echo "   make docker-db     - Start database only"
echo "   make up            - Start Tilt development environment"
echo "   make db-reset      - Reset database"
echo "   make git-sync      - Sync all repositories"
echo ""
