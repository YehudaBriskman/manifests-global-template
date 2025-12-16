#!/usr/bin/env pwsh
# status-all.ps1 - Check git status for all services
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
Write-Host "Checking status of all service repositories..." -ForegroundColor Cyan
Write-Host ""

# Parse services from config
$Services = $Config['SERVICES'] -split '\s+' | Where-Object { $_ }

# Get root directory
$RootDir = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $ScriptDir))
$ServicesDir = Join-Path $RootDir "services"

# Check status for each service
foreach ($Service in $Services) {
    $TargetDir = Join-Path $ServicesDir $Service

    if (-not (Test-Path $TargetDir)) {
        Write-Host "X ${Service}: directory not found" -ForegroundColor Red
        Write-Host ""
        continue
    }

    Write-Host "========================================" -ForegroundColor Gray
    Write-Host " ${Service}" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Gray
    Push-Location $TargetDir

    try {
        # Get current branch
        $CurrentBranch = git branch --show-current
        Write-Host "Branch: ${CurrentBranch}" -ForegroundColor Gray

        # Check for uncommitted changes
        $status = git status --porcelain 2>$null
        if ($status) {
            Write-Host "Status: Uncommitted changes" -ForegroundColor Red
            git status --short
        } else {
            Write-Host "Status: Clean" -ForegroundColor Green
        }

        # Check if ahead/behind remote
        git fetch origin 2>&1 | Out-Null
        $Local = git rev-parse HEAD 2>$null
        $Remote = git rev-parse "origin/${CurrentBranch}" 2>$null

        if ($Remote) {
            if ($Local -ne $Remote) {
                $Ahead = git rev-list --count "origin/${CurrentBranch}..HEAD" 2>$null
                $Behind = git rev-list --count "HEAD..origin/${CurrentBranch}" 2>$null

                if ([int]$Ahead -gt 0) {
                    Write-Host "Remote: ${Ahead} commit(s) ahead" -ForegroundColor Yellow
                }
                if ([int]$Behind -gt 0) {
                    Write-Host "Remote: ${Behind} commit(s) behind" -ForegroundColor Yellow
                }
            } else {
                Write-Host "Remote: Up to date" -ForegroundColor Green
            }
        } else {
            Write-Host "Remote: Not tracked" -ForegroundColor Yellow
        }

        # Latest commit
        $LastCommit = git log -1 --pretty=format:"%h - %s (%cr)" 2>$null
        if (-not $LastCommit) {
            $LastCommit = "No commits"
        }
        Write-Host "Latest: ${LastCommit}" -ForegroundColor Gray

    } catch {
        Write-Host "Error checking status: $_" -ForegroundColor Red
    } finally {
        Pop-Location
    }

    Write-Host ""
}

Write-Host "Status check complete!" -ForegroundColor Green
Write-Host ""
