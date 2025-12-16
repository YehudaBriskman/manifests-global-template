# setup.ps1 - Interactive setup script for new projects (Windows/PowerShell)

$ErrorActionPreference = "Stop"

Write-Host "╔════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  Project Setup - Manifests Configuration   ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Function to prompt for input with default value
function Get-InputWithDefault {
    param(
        [string]$Prompt,
        [string]$Default
    )

    $value = Read-Host "$Prompt [$Default]"
    if ([string]::IsNullOrWhiteSpace($value)) {
        return $Default
    }
    return $value
}

# Get project information
Write-Host "📝 Project Information" -ForegroundColor Yellow
Write-Host "────────────────────────────────────────────"
$PROJECT_NAME = Get-InputWithDefault -Prompt "Project name" -Default "my-project"
$PROJECT_NAMESPACE = Get-InputWithDefault -Prompt "Project namespace/organization" -Default "mycompany"
$GIT_ORG = Get-InputWithDefault -Prompt "Git organization URL" -Default "github.com/$PROJECT_NAMESPACE"

Write-Host ""
Write-Host "🔧 Services Configuration" -ForegroundColor Yellow
Write-Host "────────────────────────────────────────────"
$SERVICES = Get-InputWithDefault -Prompt "Services (space-separated)" -Default "api worker frontend"

Write-Host ""
Write-Host "💾 Database Configuration" -ForegroundColor Yellow
Write-Host "────────────────────────────────────────────"
$DB_NAME = Get-InputWithDefault -Prompt "Database name" -Default "${PROJECT_NAME}_db"
$DB_USER = Get-InputWithDefault -Prompt "Database user" -Default "postgres"
$DB_PASSWORD = Get-InputWithDefault -Prompt "Database password" -Default "postgres"
$DB_PORT = Get-InputWithDefault -Prompt "Database port" -Default "5432"

Write-Host ""
Write-Host "🌐 Service Ports" -ForegroundColor Yellow
Write-Host "────────────────────────────────────────────"
$API_PORT = Get-InputWithDefault -Prompt "API port" -Default "8080"
$FRONTEND_PORT = Get-InputWithDefault -Prompt "Frontend port" -Default "3000"
$WORKER_PORT = Get-InputWithDefault -Prompt "Worker port" -Default "8081"

Write-Host ""
Write-Host "🐳 Docker Configuration" -ForegroundColor Yellow
Write-Host "────────────────────────────────────────────"
$DOCKER_REGISTRY = Get-InputWithDefault -Prompt "Docker registry" -Default "docker.io/$PROJECT_NAMESPACE"

Write-Host ""
Write-Host "📦 Generating configuration files..." -ForegroundColor Yellow

# Update project.config
$configContent = @"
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
"@

Set-Content -Path "manifests\config\project.config" -Value $configContent -Encoding UTF8

# Copy environment template
if (-not (Test-Path ".env.tilt")) {
    Copy-Item "manifests\env\.env.tilt.example" ".env.tilt"

    # Update .env.tilt with values
    $envContent = Get-Content ".env.tilt" -Raw
    $envContent = $envContent -replace "PROJECT_NAME=.*", "PROJECT_NAME=$PROJECT_NAME"
    $envContent = $envContent -replace "PROJECT_NAMESPACE=.*", "PROJECT_NAMESPACE=$PROJECT_NAMESPACE"
    $envContent = $envContent -replace "DB_NAME=.*", "DB_NAME=$DB_NAME"
    $envContent = $envContent -replace "DB_PORT=.*", "DB_PORT=$DB_PORT"
    $envContent = $envContent -replace "API_PORT=.*", "API_PORT=$API_PORT"
    $envContent = $envContent -replace "FRONTEND_PORT=.*", "FRONTEND_PORT=$FRONTEND_PORT"
    Set-Content -Path ".env.tilt" -Value $envContent -Encoding UTF8

    Write-Host "✅ Created .env.tilt" -ForegroundColor Green
}

# Create .gitignore if it doesn't exist
if (-not (Test-Path ".gitignore")) {
    $gitignoreContent = @"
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
"@

    Set-Content -Path ".gitignore" -Value $gitignoreContent -Encoding UTF8
    Write-Host "✅ Created .gitignore" -ForegroundColor Green
}

Write-Host ""
Write-Host "✅ Configuration complete!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Next steps:" -ForegroundColor Cyan
Write-Host "   1. Clone repositories: .\make.ps1 setup" -ForegroundColor White
Write-Host "   2. Review and update .env.tilt" -ForegroundColor White
Write-Host "   3. Start development: .\make.ps1 up" -ForegroundColor White
Write-Host ""
Write-Host "📚 Useful commands:" -ForegroundColor Cyan
Write-Host "   .\make.ps1 help          - Show all available commands" -ForegroundColor White
Write-Host "   .\make.ps1 docker-db     - Start database only" -ForegroundColor White
Write-Host "   .\make.ps1 up            - Start Tilt development environment" -ForegroundColor White
Write-Host "   .\make.ps1 db-reset      - Reset database" -ForegroundColor White
Write-Host "   .\make.ps1 git-sync      - Sync all repositories" -ForegroundColor White
Write-Host ""
