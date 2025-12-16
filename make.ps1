#!/usr/bin/env pwsh
# make.ps1 - PowerShell task runner for development commands
# Requires: PowerShell 7+
# Usage: .\make.ps1 <command> [args]

param(
    [Parameter(Position = 0)]
    [string]$Command = "help",

    [Parameter(ValueFromRemainingArguments)]
    [string[]]$Args
)

#Requires -Version 7.0

# Script configuration
$ErrorActionPreference = "Stop"
$ScriptRoot = $PSScriptRoot
$ConfigFile = Join-Path $ScriptRoot "manifests\config\project.config"

# Color output functions
function Write-Success {
    param([string]$Message)
    Write-Host $Message -ForegroundColor Green
}

function Write-Info {
    param([string]$Message)
    Write-Host $Message -ForegroundColor Cyan
}

function Write-Warning {
    param([string]$Message)
    Write-Host $Message -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host $Message -ForegroundColor Red
}

function Write-Step {
    param([string]$Message)
    Write-Host $Message -ForegroundColor Blue
}

# Load project configuration
function Get-ProjectConfig {
    if (-not (Test-Path $ConfigFile)) {
        Write-Error "Configuration file not found: $ConfigFile"
        exit 1
    }

    $config = @{}
    Get-Content $ConfigFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line -match "^([^=]+)=(.*)$") {
            $key = $Matches[1].Trim()
            $value = $Matches[2].Trim()
            # Remove quotes and handle variable substitution
            $value = $value -replace '^["'']|["'']$', ''
            $config[$key] = $value
        }
    }
    return $config
}

# Check if command exists
function Test-Command {
    param([string]$CommandName)
    $null -ne (Get-Command $CommandName -ErrorAction SilentlyContinue)
}

# Execute a command with error handling
function Invoke-SafeCommand {
    param(
        [string]$Command,
        [string[]]$Arguments,
        [string]$Description
    )

    Write-Step "Running: $Description"
    try {
        if ($Arguments) {
            & $Command @Arguments
        } else {
            & $Command
        }
        if ($LASTEXITCODE -ne 0 -and $null -ne $LASTEXITCODE) {
            throw "Command failed with exit code: $LASTEXITCODE"
        }
    } catch {
        Write-Error "Failed: $Description"
        Write-Error $_.Exception.Message
        exit 1
    }
}

# Load environment file
function Import-EnvFile {
    param([string]$EnvFile)

    if (Test-Path $EnvFile) {
        Get-Content $EnvFile | ForEach-Object {
            $line = $_.Trim()
            if ($line -and -not $line.StartsWith("#") -and $line -match "^([^=]+)=(.*)$") {
                $name = $Matches[1].Trim()
                $value = $Matches[2].Trim() -replace '^["'']|["'']$', ''
                [Environment]::SetEnvironmentVariable($name, $value, "Process")
            }
        }
    }
}

# Command implementations
function Show-Help {
    Write-Host ""
    Write-Host "Usage: .\make.ps1 [command]" -ForegroundColor White
    Write-Host ""
    Write-Host "Available commands:" -ForegroundColor White
    Write-Host ""

    $commands = @(
        @{Name="help"; Description="Show this help message"}
        @{Name=""; Description=""}
        @{Name="Setup & Initialization:"; Description=""}
        @{Name="setup"; Description="Initial setup - clone repos and install dependencies"}
        @{Name="install"; Description="Install dependencies for all services"}
        @{Name=""; Description=""}
        @{Name="Tilt Development:"; Description=""}
        @{Name="up"; Description="Start development environment with Tilt"}
        @{Name="down"; Description="Stop Tilt environment"}
        @{Name="restart"; Description="Restart Tilt environment"}
        @{Name=""; Description=""}
        @{Name="Database Commands:"; Description=""}
        @{Name="db-migrate"; Description="Run database migrations"}
        @{Name="db-seed"; Description="Seed database with initial data"}
        @{Name="db-reset"; Description="Reset database (drop, create, migrate, seed)"}
        @{Name="db-wipe"; Description="Wipe all database tables"}
        @{Name="db-generate"; Description="Generate database schema/models"}
        @{Name="db-backup"; Description="Backup database"}
        @{Name="db-restore"; Description="Restore database from backup (usage: .\make.ps1 db-restore path\to\backup.sql.gz)"}
        @{Name=""; Description=""}
        @{Name="Docker Commands:"; Description=""}
        @{Name="docker-db"; Description="Start only database services"}
        @{Name="docker-all"; Description="Start all services with Docker Compose"}
        @{Name="docker-stop"; Description="Stop all Docker containers"}
        @{Name="docker-logs"; Description="View Docker logs"}
        @{Name=""; Description=""}
        @{Name="Git Commands:"; Description=""}
        @{Name="git-sync"; Description="Pull latest changes for all services"}
        @{Name="git-status"; Description="Check git status for all services"}
        @{Name=""; Description=""}
        @{Name="Development:"; Description=""}
        @{Name="clean"; Description="Clean build artifacts and dependencies"}
        @{Name="lint"; Description="Run linters for all services"}
        @{Name="test"; Description="Run tests for all services"}
        @{Name=""; Description=""}
        @{Name="CI/CD Setup:"; Description=""}
        @{Name="ci-setup-github"; Description="Copy GitHub Actions workflow to .github/workflows/"}
        @{Name="ci-setup-gitlab"; Description="Copy GitLab CI config to root"}
    )

    foreach ($cmd in $commands) {
        if ($cmd.Name -match ":$") {
            Write-Host ""
            Write-Host $cmd.Name -ForegroundColor Cyan
        } elseif ($cmd.Name -eq "") {
            # Empty line
        } else {
            Write-Host ("  {0,-20} {1}" -f $cmd.Name, $cmd.Description)
        }
    }
    Write-Host ""
}

function Invoke-Setup {
    Write-Step "Running initial setup..."

    $config = Get-ProjectConfig

    # Clone all repositories
    Write-Info ""
    Write-Info "Cloning all service repositories..."
    Write-Info "   Organization: $($config.GIT_ORG)"
    Write-Info ""

    $services = $config.SERVICES -split '\s+' | Where-Object { $_ }
    $servicesDir = Join-Path $ScriptRoot "services"

    if (-not (Test-Path $servicesDir)) {
        New-Item -ItemType Directory -Path $servicesDir | Out-Null
    }

    foreach ($service in $services) {
        $repoUrl = "$($config.GIT_BASE_URL)/$($config.PROJECT_NAME)-$service.git"
        $targetDir = Join-Path $servicesDir $service

        if (Test-Path $targetDir) {
            Write-Info "Skipping $service (already exists)"
        } else {
            Write-Info "Cloning $service..."
            git clone $repoUrl $targetDir
            Write-Success "$service cloned"
        }
    }

    # Copy environment template
    $envTemplate = Join-Path $ScriptRoot "manifests\env\.env.tilt.example"
    $envTarget = Join-Path $ScriptRoot ".env.tilt"

    if ((Test-Path $envTemplate) -and -not (Test-Path $envTarget)) {
        Copy-Item $envTemplate $envTarget
        Write-Success "Created .env.tilt from template"
    }

    Write-Success ""
    Write-Success "Setup complete! Next steps:"
    Write-Host "  1. Edit .env.tilt with your configuration"
    Write-Host "  2. Run: .\make.ps1 install (to install dependencies)"
    Write-Host "  3. Run: .\make.ps1 up (to start development environment)"
}

function Invoke-Up {
    if (-not (Test-Command "tilt")) {
        Write-Error "Tilt is not installed. Please install from https://tilt.dev"
        exit 1
    }

    Write-Info "Starting development environment with Tilt..."
    tilt up
}

function Invoke-Down {
    if (-not (Test-Command "tilt")) {
        Write-Error "Tilt is not installed."
        exit 1
    }

    Write-Info "Stopping Tilt environment..."
    tilt down
}

function Invoke-Restart {
    Write-Info "Restarting Tilt environment..."
    Invoke-Down
    Start-Sleep -Seconds 2
    Invoke-Up
}

function Invoke-DbMigrate {
    Write-Step "Running database migrations..."

    Import-EnvFile (Join-Path $ScriptRoot ".env.tilt")
    $config = Get-ProjectConfig

    $apiDir = Join-Path $ScriptRoot "services\api"

    if (-not (Test-Path $apiDir)) {
        Write-Error "API service directory not found: $apiDir"
        exit 1
    }

    # Determine migration tool
    $packageJson = Join-Path $apiDir "package.json"
    $goMod = Join-Path $apiDir "go.mod"
    $alembicIni = Join-Path $apiDir "alembic.ini"
    $mixExs = Join-Path $apiDir "mix.exs"

    if ((Test-Path $packageJson) -and (Select-String -Path $packageJson -Pattern "prisma" -Quiet)) {
        Write-Info "Using Prisma..."
        Push-Location $apiDir
        try {
            npm run prisma:migrate:dev
        } finally {
            Pop-Location
        }
    } elseif ((Test-Path $goMod) -and (Select-String -Path $goMod -Pattern "golang-migrate" -Quiet)) {
        Write-Info "Using golang-migrate..."
        $dbUrl = "postgres://$($config.DB_USER):$($config.DB_PASSWORD)@$($config.DB_HOST):$($config.DB_PORT)/$($config.DB_NAME)?sslmode=disable"
        migrate -path (Join-Path $apiDir "migrations") -database $dbUrl up
    } elseif (Test-Path $alembicIni) {
        Write-Info "Using Alembic..."
        Push-Location $apiDir
        try {
            alembic upgrade head
        } finally {
            Pop-Location
        }
    } elseif (Test-Path $mixExs) {
        Write-Info "Using Ecto..."
        Push-Location $apiDir
        try {
            mix ecto.migrate
        } finally {
            Pop-Location
        }
    } else {
        Write-Info "Running SQL migrations..."
        $migrationsDir = Join-Path $apiDir "migrations"
        if (Test-Path $migrationsDir) {
            $env:PGPASSWORD = $config.DB_PASSWORD
            Get-ChildItem $migrationsDir -Filter "*.sql" | ForEach-Object {
                Write-Info "  Applying $($_.Name)..."
                psql -h $config.DB_HOST -p $config.DB_PORT -U $config.DB_USER -d $config.DB_NAME -f $_.FullName
            }
        } else {
            Write-Error "No migrations directory found at: $migrationsDir"
            exit 1
        }
    }

    Write-Success "Migrations completed successfully!"
}

function Invoke-DbSeed {
    Write-Step "Seeding database with initial data..."

    $seedScript = Join-Path $ScriptRoot "manifests\scripts\db\seed.sh"
    if (Test-Path $seedScript) {
        bash $seedScript
    } else {
        Write-Warning "Seed script not found. Implement seeding in your API service."

        $apiDir = Join-Path $ScriptRoot "services\api"
        if (Test-Path (Join-Path $apiDir "package.json")) {
            Push-Location $apiDir
            try {
                if (Select-String -Path "package.json" -Pattern "seed" -Quiet) {
                    npm run seed
                }
            } finally {
                Pop-Location
            }
        }
    }

    Write-Success "Database seeded successfully!"
}

function Invoke-DbReset {
    Write-Step "Resetting database..."

    $seedScript = Join-Path $ScriptRoot "manifests\scripts\db\reset.sh"
    if (Test-Path $seedScript) {
        bash $seedScript
    } else {
        Write-Warning "This will drop and recreate the database!"
        $confirmation = Read-Host "Are you sure? (yes/no)"

        if ($confirmation -eq "yes") {
            Invoke-DbWipe
            Invoke-DbMigrate
            Invoke-DbSeed
        } else {
            Write-Info "Database reset cancelled."
        }
    }

    Write-Success "Database reset complete!"
}

function Invoke-DbWipe {
    Write-Step "Wiping all database tables..."

    $wipeScript = Join-Path $ScriptRoot "manifests\scripts\db\wipe.sh"
    if (Test-Path $wipeScript) {
        bash $wipeScript
    } else {
        Write-Warning "This will delete all data from the database!"
        $confirmation = Read-Host "Are you sure? (yes/no)"

        if ($confirmation -ne "yes") {
            Write-Info "Database wipe cancelled."
            return
        }

        Import-EnvFile (Join-Path $ScriptRoot ".env.tilt")
        $config = Get-ProjectConfig

        $env:PGPASSWORD = $config.DB_PASSWORD
        $dropTables = @"
DO `$`$ DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT tablename FROM pg_tables WHERE schemaname = 'public') LOOP
        EXECUTE 'DROP TABLE IF EXISTS ' || quote_ident(r.tablename) || ' CASCADE';
    END LOOP;
END `$`$;
"@

        Write-Info "Dropping all tables..."
        $dropTables | psql -h $config.DB_HOST -p $config.DB_PORT -U $config.DB_USER -d $config.DB_NAME
    }

    Write-Success "Database wiped successfully!"
}

function Invoke-DbGenerate {
    Write-Step "Generating database schema/models..."

    $apiDir = Join-Path $ScriptRoot "services\api"

    if (Test-Path (Join-Path $apiDir "package.json")) {
        Push-Location $apiDir
        try {
            if (Select-String -Path "package.json" -Pattern "prisma" -Quiet) {
                Write-Info "Generating Prisma client..."
                npm run prisma:generate
            }
        } finally {
            Pop-Location
        }
    }

    Write-Success "Schema generation complete!"
}

function Invoke-DbBackup {
    Write-Step "Backing up database..."

    Import-EnvFile (Join-Path $ScriptRoot ".env.tilt")
    $config = Get-ProjectConfig

    $backupDir = Join-Path $ScriptRoot "backups"
    if (-not (Test-Path $backupDir)) {
        New-Item -ItemType Directory -Path $backupDir | Out-Null
    }

    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $backupFile = Join-Path $backupDir "backup_$timestamp.sql"

    $env:PGPASSWORD = $config.DB_PASSWORD
    Write-Info "Creating backup: $backupFile"

    pg_dump -h $config.DB_HOST -p $config.DB_PORT -U $config.DB_USER -d $config.DB_NAME -F c -f $backupFile

    # Compress backup
    if (Test-Command "gzip") {
        Write-Info "Compressing backup..."
        gzip $backupFile
        $backupFile = "$backupFile.gz"
    }

    Write-Success "Backup created: $backupFile"
}

function Invoke-DbRestore {
    param([string]$BackupPath)

    if (-not $BackupPath) {
        Write-Error "Usage: .\make.ps1 db-restore <path-to-backup>"
        exit 1
    }

    if (-not (Test-Path $BackupPath)) {
        Write-Error "Backup file not found: $BackupPath"
        exit 1
    }

    Write-Step "Restoring database from: $BackupPath"
    Write-Warning "This will overwrite the current database!"
    $confirmation = Read-Host "Are you sure? (yes/no)"

    if ($confirmation -ne "yes") {
        Write-Info "Database restore cancelled."
        return
    }

    Import-EnvFile (Join-Path $ScriptRoot ".env.tilt")
    $config = Get-ProjectConfig

    $env:PGPASSWORD = $config.DB_PASSWORD

    # Decompress if needed
    $tempFile = $BackupPath
    if ($BackupPath -match '\.gz$') {
        Write-Info "Decompressing backup..."
        $tempFile = $BackupPath -replace '\.gz$', ''
        gunzip -c $BackupPath | Out-File -FilePath $tempFile -Encoding ASCII
    }

    Write-Info "Restoring database..."
    pg_restore -h $config.DB_HOST -p $config.DB_PORT -U $config.DB_USER -d $config.DB_NAME -c $tempFile

    # Clean up temp file
    if ($tempFile -ne $BackupPath -and (Test-Path $tempFile)) {
        Remove-Item $tempFile
    }

    Write-Success "Database restored successfully!"
}

function Invoke-DockerDb {
    if (-not (Test-Command "docker-compose")) {
        Write-Error "docker-compose is not installed."
        exit 1
    }

    Write-Info "Starting database services..."
    $composeFile = Join-Path $ScriptRoot "manifests\docker\docker-compose.db.yml"

    if (-not (Test-Path $composeFile)) {
        Write-Error "Docker Compose file not found: $composeFile"
        exit 1
    }

    docker-compose -f $composeFile up -d
    Write-Success "Database services started!"
}

function Invoke-DockerAll {
    if (-not (Test-Command "docker-compose")) {
        Write-Error "docker-compose is not installed."
        exit 1
    }

    Write-Info "Starting all services with Docker Compose..."
    $composeFile = Join-Path $ScriptRoot "manifests\docker\docker-compose.yml"

    if (-not (Test-Path $composeFile)) {
        Write-Error "Docker Compose file not found: $composeFile"
        exit 1
    }

    docker-compose -f $composeFile up -d
    Write-Success "All services started!"
}

function Invoke-DockerStop {
    if (-not (Test-Command "docker-compose")) {
        Write-Error "docker-compose is not installed."
        exit 1
    }

    Write-Info "Stopping all Docker containers..."

    $composeFile = Join-Path $ScriptRoot "manifests\docker\docker-compose.yml"
    $dbComposeFile = Join-Path $ScriptRoot "manifests\docker\docker-compose.db.yml"

    if (Test-Path $composeFile) {
        docker-compose -f $composeFile down
    }

    if (Test-Path $dbComposeFile) {
        docker-compose -f $dbComposeFile down
    }

    Write-Success "All containers stopped!"
}

function Invoke-DockerLogs {
    if (-not (Test-Command "docker-compose")) {
        Write-Error "docker-compose is not installed."
        exit 1
    }

    Write-Info "Viewing Docker logs..."
    $composeFile = Join-Path $ScriptRoot "manifests\docker\docker-compose.yml"

    if (Test-Path $composeFile) {
        docker-compose -f $composeFile logs -f
    } else {
        Write-Error "Docker Compose file not found: $composeFile"
        exit 1
    }
}

function Invoke-GitSync {
    Write-Step "Pulling latest changes for all services..."

    $servicesDir = Join-Path $ScriptRoot "services"
    if (-not (Test-Path $servicesDir)) {
        Write-Error "Services directory not found: $servicesDir"
        exit 1
    }

    Get-ChildItem $servicesDir -Directory | ForEach-Object {
        $serviceDir = $_.FullName
        $serviceName = $_.Name

        if (Test-Path (Join-Path $serviceDir ".git")) {
            Write-Info ""
            Write-Info "Syncing $serviceName..."
            Push-Location $serviceDir
            try {
                git pull
                Write-Success "$serviceName synced"
            } catch {
                Write-Warning "Failed to sync $serviceName"
            } finally {
                Pop-Location
            }
        }
    }

    Write-Success ""
    Write-Success "All services synced!"
}

function Invoke-GitStatus {
    Write-Step "Checking git status for all services..."

    $servicesDir = Join-Path $ScriptRoot "services"
    if (-not (Test-Path $servicesDir)) {
        Write-Error "Services directory not found: $servicesDir"
        exit 1
    }

    Get-ChildItem $servicesDir -Directory | ForEach-Object {
        $serviceDir = $_.FullName
        $serviceName = $_.Name

        if (Test-Path (Join-Path $serviceDir ".git")) {
            Write-Info ""
            Write-Info "=== $serviceName ==="
            Push-Location $serviceDir
            try {
                git status -sb
                $hasChanges = git status --porcelain
                if ($hasChanges) {
                    Write-Warning "  Has uncommitted changes"
                }
            } finally {
                Pop-Location
            }
        }
    }

    Write-Info ""
}

function Invoke-Install {
    Write-Step "Installing dependencies for all services..."

    $servicesDir = Join-Path $ScriptRoot "services"
    if (-not (Test-Path $servicesDir)) {
        Write-Error "Services directory not found: $servicesDir"
        exit 1
    }

    Get-ChildItem $servicesDir -Directory | ForEach-Object {
        $serviceDir = $_.FullName
        $serviceName = $_.Name

        Write-Info ""
        Write-Info "Installing dependencies for $serviceName..."
        Push-Location $serviceDir
        try {
            # Node.js
            if (Test-Path "package.json") {
                Write-Info "  Running npm install..."
                npm install
            }
            # Python
            elseif (Test-Path "requirements.txt") {
                Write-Info "  Running pip install..."
                pip install -r requirements.txt
            }
            # Go
            elseif (Test-Path "go.mod") {
                Write-Info "  Running go mod download..."
                go mod download
            }
            # Rust
            elseif (Test-Path "Cargo.toml") {
                Write-Info "  Running cargo build..."
                cargo build
            }
            # Ruby
            elseif (Test-Path "Gemfile") {
                Write-Info "  Running bundle install..."
                bundle install
            }
            # Elixir
            elseif (Test-Path "mix.exs") {
                Write-Info "  Running mix deps.get..."
                mix deps.get
            }
            else {
                Write-Warning "  No package manager detected, skipping..."
            }

            Write-Success "$serviceName dependencies installed"
        } catch {
            Write-Warning "Failed to install dependencies for $serviceName"
        } finally {
            Pop-Location
        }
    }

    Write-Success ""
    Write-Success "All dependencies installed!"
}

function Invoke-Clean {
    Write-Step "Cleaning build artifacts and dependencies..."

    $servicesDir = Join-Path $ScriptRoot "services"
    if (-not (Test-Path $servicesDir)) {
        Write-Warning "Services directory not found, nothing to clean."
        return
    }

    $dirsToRemove = @("node_modules", "dist", "build", "__pycache__", "target", ".next", "out", "coverage")

    foreach ($dirName in $dirsToRemove) {
        Write-Info "Removing $dirName directories..."
        Get-ChildItem $servicesDir -Directory -Recurse -Filter $dirName -ErrorAction SilentlyContinue | ForEach-Object {
            Write-Host "  Removing: $($_.FullName)"
            Remove-Item $_.FullName -Recurse -Force
        }
    }

    # Remove Python cache files
    Get-ChildItem $servicesDir -File -Recurse -Filter "*.pyc" -ErrorAction SilentlyContinue | ForEach-Object {
        Remove-Item $_.FullName -Force
    }

    Write-Success "Clean complete!"
}

function Invoke-Lint {
    Write-Step "Running linters for all services..."

    $servicesDir = Join-Path $ScriptRoot "services"
    if (-not (Test-Path $servicesDir)) {
        Write-Error "Services directory not found: $servicesDir"
        exit 1
    }

    Get-ChildItem $servicesDir -Directory | ForEach-Object {
        $serviceDir = $_.FullName
        $serviceName = $_.Name

        if (Test-Path (Join-Path $serviceDir "package.json")) {
            Write-Info ""
            Write-Info "Linting $serviceName..."
            Push-Location $serviceDir
            try {
                if (Select-String -Path "package.json" -Pattern '"lint"' -Quiet) {
                    npm run lint
                    Write-Success "$serviceName linted"
                } else {
                    Write-Warning "$serviceName has no lint script"
                }
            } catch {
                Write-Warning "Linting failed for $serviceName"
            } finally {
                Pop-Location
            }
        }
    }

    Write-Success ""
    Write-Success "Linting complete!"
}

function Invoke-Test {
    Write-Step "Running tests for all services..."

    $servicesDir = Join-Path $ScriptRoot "services"
    if (-not (Test-Path $servicesDir)) {
        Write-Error "Services directory not found: $servicesDir"
        exit 1
    }

    Get-ChildItem $servicesDir -Directory | ForEach-Object {
        $serviceDir = $_.FullName
        $serviceName = $_.Name

        Write-Info ""
        Write-Info "Testing $serviceName..."
        Push-Location $serviceDir
        try {
            # Node.js
            if (Test-Path "package.json") {
                if (Select-String -Path "package.json" -Pattern '"test"' -Quiet) {
                    npm test
                    Write-Success "$serviceName tests passed"
                } else {
                    Write-Warning "$serviceName has no test script"
                }
            }
            # Python
            elseif (Test-Path "pytest.ini") {
                pytest
                Write-Success "$serviceName tests passed"
            }
            # Go
            elseif (Test-Path "go.mod") {
                go test ./...
                Write-Success "$serviceName tests passed"
            }
            # Rust
            elseif (Test-Path "Cargo.toml") {
                cargo test
                Write-Success "$serviceName tests passed"
            }
            else {
                Write-Warning "$serviceName has no test configuration"
            }
        } catch {
            Write-Warning "Tests failed for $serviceName"
        } finally {
            Pop-Location
        }
    }

    Write-Success ""
    Write-Success "Testing complete!"
}

function Invoke-CiSetupGithub {
    Write-Step "Setting up GitHub Actions workflow..."

    $workflowDir = Join-Path $ScriptRoot ".github\workflows"
    $sourceFile = Join-Path $ScriptRoot "manifests\ci\github-actions.yml"
    $targetFile = Join-Path $workflowDir "ci.yml"

    if (-not (Test-Path $sourceFile)) {
        Write-Error "Source workflow file not found: $sourceFile"
        exit 1
    }

    if (-not (Test-Path $workflowDir)) {
        New-Item -ItemType Directory -Path $workflowDir -Force | Out-Null
    }

    Copy-Item $sourceFile $targetFile -Force
    Write-Success "GitHub Actions workflow copied to: $targetFile"
    Write-Info "Don't forget to commit and push the changes!"
}

function Invoke-CiSetupGitlab {
    Write-Step "Setting up GitLab CI configuration..."

    $sourceFile = Join-Path $ScriptRoot "manifests\ci\gitlab-ci.yml"
    $targetFile = Join-Path $ScriptRoot ".gitlab-ci.yml"

    if (-not (Test-Path $sourceFile)) {
        Write-Error "Source CI file not found: $sourceFile"
        exit 1
    }

    Copy-Item $sourceFile $targetFile -Force
    Write-Success "GitLab CI configuration copied to: $targetFile"
    Write-Info "Don't forget to commit and push the changes!"
}

# Main command dispatcher
switch ($Command.ToLower()) {
    "help" { Show-Help }
    "setup" { Invoke-Setup }
    "up" { Invoke-Up }
    "down" { Invoke-Down }
    "restart" { Invoke-Restart }
    "db-migrate" { Invoke-DbMigrate }
    "db-seed" { Invoke-DbSeed }
    "db-reset" { Invoke-DbReset }
    "db-wipe" { Invoke-DbWipe }
    "db-generate" { Invoke-DbGenerate }
    "db-backup" { Invoke-DbBackup }
    "db-restore" { Invoke-DbRestore -BackupPath ($Args[0]) }
    "docker-db" { Invoke-DockerDb }
    "docker-all" { Invoke-DockerAll }
    "docker-stop" { Invoke-DockerStop }
    "docker-logs" { Invoke-DockerLogs }
    "git-sync" { Invoke-GitSync }
    "git-status" { Invoke-GitStatus }
    "install" { Invoke-Install }
    "clean" { Invoke-Clean }
    "lint" { Invoke-Lint }
    "test" { Invoke-Test }
    "ci-setup-github" { Invoke-CiSetupGithub }
    "ci-setup-gitlab" { Invoke-CiSetupGitlab }
    default {
        Write-Error "Unknown command: $Command"
        Write-Host ""
        Show-Help
        exit 1
    }
}
