#!/usr/bin/env pwsh
# tilt_dependencies.ps1 - Install required Tilt extensions and tools
# Requires: PowerShell 7+

#Requires -Version 7.0

$ErrorActionPreference = "Stop"

# Get script directory and load config
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ConfigPath = Join-Path $ScriptDir "..\config\project.config"

Write-Host ""
Write-Host "Installing Tilt dependencies..." -ForegroundColor Cyan
Write-Host ""

# Check if config file exists
if (Test-Path $ConfigPath) {
    Write-Host "Loading configuration from: $ConfigPath" -ForegroundColor DarkGray
    # Note: Bash config files can't be directly sourced in PowerShell
    # If you need the config, consider creating a project.config.json or .env file
} else {
    Write-Host "Configuration file not found: $ConfigPath" -ForegroundColor Yellow
}

# Check if Tilt is installed
Write-Host "Checking for Tilt installation..." -ForegroundColor White
$tiltCmd = Get-Command tilt -ErrorAction SilentlyContinue

if (-not $tiltCmd) {
    Write-Host ""
    Write-Host "ERROR: Tilt is not installed." -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install Tilt first:" -ForegroundColor Yellow
    Write-Host "  Windows (via Scoop):  " -NoNewline; Write-Host "scoop bucket add tilt-dev https://github.com/tilt-dev/scoop-bucket && scoop install tilt" -ForegroundColor White
    Write-Host "  Windows (via Chocolatey): " -NoNewline; Write-Host "choco install tilt" -ForegroundColor White
    Write-Host "  macOS:                " -NoNewline; Write-Host "brew install tilt" -ForegroundColor White
    Write-Host "  Linux:                " -NoNewline; Write-Host "curl -fsSL https://raw.githubusercontent.com/tilt-dev/tilt/master/scripts/install.sh | bash" -ForegroundColor White
    Write-Host ""
    Write-Host "Or download from: " -NoNewline; Write-Host "https://docs.tilt.dev/install.html" -ForegroundColor Cyan
    Write-Host ""
    exit 1
}

Write-Host "  Tilt found: " -NoNewline -ForegroundColor Green
Write-Host "$($tiltCmd.Source)" -ForegroundColor DarkGray

try {
    $tiltVersion = & tilt version 2>$null
    Write-Host "  Version: " -NoNewline -ForegroundColor Green
    Write-Host "$tiltVersion" -ForegroundColor DarkGray
} catch {
    Write-Host "  (Unable to determine version)" -ForegroundColor DarkGray
}

Write-Host ""

# List Tilt extensions that should be available
Write-Host "Required Tilt extensions:" -ForegroundColor White
$extensions = @(
    "dotenv",
    "restart_process",
    "secret",
    "helm_remote",
    "namespace",
    "local_output"
)

foreach ($ext in $extensions) {
    Write-Host "  - $ext" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "Note: Tilt extensions are loaded automatically from https://github.com/tilt-dev/tilt-extensions" -ForegroundColor DarkGray
Write-Host "      when referenced in your Tiltfile (e.g., load('ext://dotenv', 'dotenv'))" -ForegroundColor DarkGray
Write-Host ""

# Create .tiltignore if it doesn't exist
$tiltignorePath = Join-Path $PSScriptRoot "..\..\..\.tiltignore"
$tiltignorePath = [System.IO.Path]::GetFullPath($tiltignorePath)

if (-not (Test-Path $tiltignorePath)) {
    Write-Host "Creating .tiltignore file..." -ForegroundColor White

    $tiltignoreContent = @"
# Tilt ignore patterns
.git/
.env
*.log
node_modules/
__pycache__/
*.pyc
.DS_Store
vendor/
target/
dist/
build/
"@

    try {
        Set-Content -Path $tiltignorePath -Value $tiltignoreContent -Encoding UTF8
        Write-Host "  Created .tiltignore" -ForegroundColor Green
    }
    catch {
        Write-Host "  Failed to create .tiltignore: $_" -ForegroundColor Yellow
    }
} else {
    Write-Host "  .tiltignore already exists" -ForegroundColor DarkGray
}

Write-Host ""

# Check for Docker
Write-Host "Checking for Docker..." -ForegroundColor White
$dockerCmd = Get-Command docker -ErrorAction SilentlyContinue

if (-not $dockerCmd) {
    Write-Host "  WARNING: Docker is not installed. Some features may not work." -ForegroundColor Yellow
    Write-Host "  Install Docker Desktop: " -NoNewline
    Write-Host "https://docs.docker.com/desktop/install/windows-install/" -ForegroundColor Cyan
} else {
    Write-Host "  Docker found" -ForegroundColor Green

    try {
        $dockerVersion = & docker version --format '{{.Server.Version}}' 2>$null
        if ($dockerVersion) {
            Write-Host "  Version: $dockerVersion" -ForegroundColor DarkGray
        }
    } catch {
        Write-Host "  (Docker daemon may not be running)" -ForegroundColor Yellow
    }
}

Write-Host ""

# Check for kubectl (if using Kubernetes)
Write-Host "Checking for kubectl..." -ForegroundColor White
$kubectlCmd = Get-Command kubectl -ErrorAction SilentlyContinue

if ($kubectlCmd) {
    Write-Host "  kubectl found" -ForegroundColor Green

    try {
        $kubectlVersion = & kubectl version --client --short 2>$null
        if ($kubectlVersion) {
            Write-Host "  Version: $kubectlVersion" -ForegroundColor DarkGray
        }
    } catch {
        # Ignore version check errors
    }
} else {
    Write-Host "  kubectl not found (optional, only needed for Kubernetes)" -ForegroundColor DarkGray
}

Write-Host ""
Write-Host "================================================================" -ForegroundColor DarkGray
Write-Host "Tilt dependencies check complete!" -ForegroundColor Green
Write-Host "================================================================" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Copy environment file:" -ForegroundColor White
Write-Host "     " -NoNewline
Write-Host "Copy-Item manifests\env\.env.tilt.example .env.tilt" -ForegroundColor Cyan
Write-Host ""
Write-Host "  2. Edit .env.tilt with your settings:" -ForegroundColor White
Write-Host "     " -NoNewline
Write-Host "notepad .env.tilt" -ForegroundColor Cyan
Write-Host "     " -NoNewline -ForegroundColor DarkGray
Write-Host "# Or use your preferred editor" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  3. Start Tilt:" -ForegroundColor White
Write-Host "     " -NoNewline
Write-Host "tilt up" -ForegroundColor Cyan
Write-Host ""
