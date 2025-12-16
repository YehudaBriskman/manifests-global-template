# reset.ps1 - Reset database (drop, create, migrate, seed)
# PowerShell 7+ version

param(
    [switch]$Force
)

$ErrorActionPreference = "Stop"

# Get script directory and load config
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ConfigFile = Join-Path (Split-Path (Split-Path $ScriptDir -Parent) -Parent) "config\project.config"

# Function to load config file
function Load-Config {
    param([string]$ConfigPath)

    if (-not (Test-Path $ConfigPath)) {
        Write-Host "Error: Config file not found: $ConfigPath" -ForegroundColor Red
        exit 1
    }

    Get-Content $ConfigPath | ForEach-Object {
        if ($_ -match '^\s*([^#][^=]+?)\s*=\s*(.+?)\s*$') {
            $name = $matches[1]
            $value = $matches[2]
            # Handle variable expansion
            $value = $value -replace '\$\{([^}]+)\}', '$env:$1'
            $value = $ExecutionContext.InvokeCommand.ExpandString($value)
            Set-Item -Path "env:$name" -Value $value
        }
    }
}

# Load configuration
Load-Config -ConfigPath $ConfigFile

# Load .env.tilt if it exists
$EnvFile = ".env.tilt"
if (Test-Path $EnvFile) {
    Get-Content $EnvFile | ForEach-Object {
        if ($_ -match '^\s*([^#][^=]+?)\s*=\s*(.+?)\s*$') {
            $name = $matches[1]
            $value = $matches[2]
            # Remove quotes if present
            $value = $value -replace '^[''"]|[''"]$', ''
            Set-Item -Path "env:$name" -Value $value
        }
    }
}

Write-Host "WARNING: This will DELETE ALL DATA in the database!" -ForegroundColor Red
Write-Host "   Database: $env:DB_NAME" -ForegroundColor Yellow
Write-Host "   Host: $env:DB_HOST`:$env:DB_PORT" -ForegroundColor Yellow
Write-Host ""

# Skip confirmation if -Force flag is provided
if (-not $Force) {
    $confirmation = Read-Host "Are you sure you want to continue? (yes/no)"
    if ($confirmation -ne "yes") {
        Write-Host "Reset cancelled" -ForegroundColor Yellow
        exit 1
    }
}

try {
    Write-Host "Dropping database..." -ForegroundColor Cyan
    $env:PGPASSWORD = $env:DB_PASSWORD
    $dropCmd = "DROP DATABASE IF EXISTS $env:DB_NAME;"
    psql -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER -d postgres -c $dropCmd
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to drop database"
    }

    Write-Host "Creating database..." -ForegroundColor Cyan
    $createCmd = "CREATE DATABASE $env:DB_NAME;"
    psql -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER -d postgres -c $createCmd
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create database"
    }

    Write-Host "Running migrations..." -ForegroundColor Cyan
    $migrateScript = Join-Path $ScriptDir "migrate.ps1"
    & $migrateScript
    if ($LASTEXITCODE -ne 0) {
        throw "Migrations failed"
    }

    Write-Host "Seeding database..." -ForegroundColor Cyan
    $seedScript = Join-Path $ScriptDir "seed.ps1"
    & $seedScript
    if ($LASTEXITCODE -ne 0) {
        throw "Seeding failed"
    }

    Write-Host ""
    Write-Host "Database reset completed successfully!" -ForegroundColor Green
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
    exit 1
}
