#!/usr/bin/env pwsh
# sync-all.ps1 - Pull latest changes for all services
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
        if ($line -and -not $line.StartsWith('#')) {
            if ($line -match '^([^=]+)=(.*)$') {
                $key = $matches[1].Trim()
                $value = $matches[2].Trim()
                $value = $value -replace '^["'']|["'']$', ''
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
Write-Host "Syncing all service repositories..." -ForegroundColor Cyan
Write-Host ""

# Parse services from config
$Services = $Config['SERVICES'] -split '\s+' | Where-Object { $_ }

# Get root directory
$RootDir = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $ScriptDir))
$ServicesDir = Join-Path $RootDir "services"

# Track if any service had changes
$ChangesDetected = $false

# Sync each service
foreach ($Service in $Services) {
    $TargetDir = Join-Path $ServicesDir $Service

    if (-not (Test-Path $TargetDir)) {
        Write-Host "${Service}: directory not found (run clone-all.ps1 first)" -ForegroundColor Yellow
        continue
    }

    Write-Host "${Service}:" -ForegroundColor Cyan
    Push-Location $TargetDir

    try {
        # Check for uncommitted changes
        $status = git status --porcelain 2>$null
        if ($status) {
            Write-Host "   Warning: Uncommitted changes detected" -ForegroundColor Yellow
            git status --short
            Write-Host ""
            continue
        }

        # Fetch latest
        $CurrentBranch = git branch --show-current
        Write-Host "   Branch: ${CurrentBranch}" -ForegroundColor Gray

        # Fetch and check for updates
        git fetch origin 2>&1 | Out-Null
        $Local = git rev-parse HEAD
        $Remote = git rev-parse "origin/${CurrentBranch}" 2>$null

        if ($Local -eq $Remote) {
            Write-Host "   Already up to date" -ForegroundColor Green
        } else {
            Write-Host "   Pulling changes..." -ForegroundColor Cyan
            git pull origin $CurrentBranch
            if ($LASTEXITCODE -eq 0) {
                Write-Host "   Updated" -ForegroundColor Green
                $ChangesDetected = $true
            } else {
                Write-Host "   Failed to pull changes" -ForegroundColor Red
            }
        }

    } catch {
        Write-Host "   Error syncing ${Service}: $_" -ForegroundColor Red
    } finally {
        Pop-Location
    }

    Write-Host ""
}

if ($ChangesDetected) {
    Write-Host "Some services were updated!" -ForegroundColor Green
    Write-Host "   Consider restarting: tilt down && tilt up" -ForegroundColor Yellow
} else {
    Write-Host "All services are up to date!" -ForegroundColor Green
}
Write-Host ""
