#!/usr/bin/env pwsh
# setup-all.ps1 - Setup all services (install dependencies, etc.)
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
Write-Host "Setting up all service repositories..." -ForegroundColor Cyan
Write-Host ""

# Parse services from config
$Services = $Config['SERVICES'] -split '\s+' | Where-Object { $_ }

# Get root directory
$RootDir = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $ScriptDir))
$ServicesDir = Join-Path $RootDir "services"

# Setup each service
foreach ($Service in $Services) {
    $TargetDir = Join-Path $ServicesDir $Service

    if (-not (Test-Path $TargetDir)) {
        Write-Host "${Service}: directory not found (skipping)" -ForegroundColor Yellow
        continue
    }

    Write-Host "Setting up ${Service}..." -ForegroundColor Cyan
    Push-Location $TargetDir

    try {
        # Detect and run appropriate setup
        if (Test-Path "package.json") {
            Write-Host "   Installing npm dependencies..." -ForegroundColor Gray
            npm install
            if ($LASTEXITCODE -ne 0) { throw "npm install failed" }

        } elseif (Test-Path "go.mod") {
            Write-Host "   Downloading Go modules..." -ForegroundColor Gray
            go mod download
            if ($LASTEXITCODE -ne 0) { throw "go mod download failed" }

        } elseif (Test-Path "requirements.txt") {
            Write-Host "   Installing Python dependencies..." -ForegroundColor Gray
            if (Test-Path "venv") {
                if ($IsWindows) {
                    & ".\venv\Scripts\Activate.ps1"
                } else {
                    & "venv/bin/Activate.ps1"
                }
            } else {
                python -m venv venv
                if ($IsWindows) {
                    & ".\venv\Scripts\Activate.ps1"
                } else {
                    & "venv/bin/Activate.ps1"
                }
            }
            pip install -r requirements.txt
            if ($LASTEXITCODE -ne 0) { throw "pip install failed" }

        } elseif (Test-Path "Cargo.toml") {
            Write-Host "   Building Rust project..." -ForegroundColor Gray
            cargo build
            if ($LASTEXITCODE -ne 0) { throw "cargo build failed" }

        } elseif (Test-Path "mix.exs") {
            Write-Host "   Installing Elixir dependencies..." -ForegroundColor Gray
            mix deps.get
            if ($LASTEXITCODE -ne 0) { throw "mix deps.get failed" }

        } elseif (Test-Path "Gemfile") {
            Write-Host "   Installing Ruby gems..." -ForegroundColor Gray
            bundle install
            if ($LASTEXITCODE -ne 0) { throw "bundle install failed" }

        } else {
            Write-Host "   No package manager detected" -ForegroundColor Yellow
        }

        # Copy environment file if example exists
        if ((Test-Path ".env.example") -and -not (Test-Path ".env")) {
            Write-Host "   Copying .env.example to .env" -ForegroundColor Gray
            Copy-Item ".env.example" ".env"
            Write-Host "   Don't forget to configure .env" -ForegroundColor Yellow
        }

        # Copy service-specific env from manifests if it exists
        $EnvTemplate = Join-Path $TargetDir "..\..\manifests\env\.env.${Service}.example"
        if ((Test-Path $EnvTemplate) -and -not (Test-Path ".env")) {
            Write-Host "   Copying environment template from manifests" -ForegroundColor Gray
            Copy-Item $EnvTemplate ".env"
        }

        Write-Host "   ${Service} setup complete" -ForegroundColor Green

    } catch {
        Write-Host "   Error setting up ${Service}: $_" -ForegroundColor Red
    } finally {
        Pop-Location
    }

    Write-Host ""
}

Write-Host "All services setup completed!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Review and update .env files in each service" -ForegroundColor Gray
Write-Host "  2. Run: tilt up" -ForegroundColor Gray
Write-Host ""
