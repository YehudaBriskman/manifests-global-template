#!/usr/bin/env pwsh
# clone-all.ps1 - Clone all related service repositories
# Requires: PowerShell 7+

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

# Get script directory and load config
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ConfigPath = Join-Path $ScriptDir "..\..\config\project.config"

# Function to load config file
function Import-Config {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        Write-Host "Error: Config file not found at $Path" -ForegroundColor Red
        exit 1
    }

    $config = @{}
    Get-Content $Path | ForEach-Object {
        $line = $_.Trim()
        # Skip comments and empty lines
        if ($line -and -not $line.StartsWith('#')) {
            # Handle variable expansion in config
            if ($line -match '^([^=]+)=(.*)$') {
                $key = $matches[1].Trim()
                $value = $matches[2].Trim()

                # Remove quotes if present
                $value = $value -replace '^["'']|["'']$', ''

                # Expand variables already in config
                $value = $value -replace '\$\{([^}]+)\}', {
                    param($match)
                    $varName = $match.Groups[1].Value
                    if ($config.ContainsKey($varName)) {
                        $config[$varName]
                    } else {
                        $match.Value
                    }
                }

                $config[$key] = $value
            }
        }
    }
    return $config
}

# Load configuration
$Config = Import-Config -Path $ConfigPath

# Load .env.tilt if it exists
$EnvTiltPath = Join-Path $ScriptDir "..\..\..\.env.tilt"
if (Test-Path $EnvTiltPath) {
    Write-Host "Loading .env.tilt..." -ForegroundColor Cyan
    Get-Content $EnvTiltPath | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith('#')) {
            if ($line -match '^([^=]+)=(.*)$') {
                $key = $matches[1].Trim()
                $value = $matches[2].Trim() -replace '^["'']|["'']$', ''
                $Config[$key] = $value
            }
        }
    }
}

Write-Host ""
Write-Host "Cloning all service repositories..." -ForegroundColor Cyan
Write-Host "   Organization: $($Config['GIT_ORG'])" -ForegroundColor Gray
Write-Host ""

# Parse services from config
$Services = $Config['SERVICES'] -split '\s+' | Where-Object { $_ }

# Get root directory (3 levels up from script)
$RootDir = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $ScriptDir))

# Create services directory if it doesn't exist
$ServicesDir = Join-Path $RootDir "services"
if (-not (Test-Path $ServicesDir)) {
    New-Item -ItemType Directory -Path $ServicesDir -Force | Out-Null
}

# Clone each service
foreach ($Service in $Services) {
    $RepoUrl = "$($Config['GIT_BASE_URL'])/$($Config['PROJECT_NAME'])-${Service}.git"
    $TargetDir = Join-Path $ServicesDir $Service

    if (Test-Path $TargetDir) {
        Write-Host "Skipping ${Service} (already exists)" -ForegroundColor Yellow
    } else {
        Write-Host "Cloning ${Service}..." -ForegroundColor Cyan
        try {
            git clone $RepoUrl $TargetDir
            Write-Host "  ${Service} cloned" -ForegroundColor Green
        } catch {
            Write-Host "  Failed to clone ${Service}: $_" -ForegroundColor Red
        }
    }
    Write-Host ""
}

Write-Host "All repositories cloned successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Run: .\manifests\scripts\git\setup-all.ps1" -ForegroundColor Gray
Write-Host "  2. Install dependencies for each service" -ForegroundColor Gray
Write-Host "  3. Run: tilt up" -ForegroundColor Gray
Write-Host ""
