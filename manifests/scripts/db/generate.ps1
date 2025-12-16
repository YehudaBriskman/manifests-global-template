# generate.ps1 - Generate database schema/models
# PowerShell 7+ version

param()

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

Write-Host "Generating database schema/models..." -ForegroundColor Cyan

try {
    # Detect and run appropriate generation tool
    if (Test-Path "services\api\prisma\schema.prisma") {
        # Prisma generate
        Write-Host "Using Prisma..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            npx prisma generate
            Write-Host "Prisma client generated" -ForegroundColor Green

            # Optionally generate ERD
            if (Get-Command "prisma-erd-generator" -ErrorAction SilentlyContinue) {
                npx prisma-erd-generator
                Write-Host "ERD diagram generated" -ForegroundColor Green
            }
        } finally {
            Pop-Location
        }
    }
    elseif ((Test-Path "services\api\go.mod") -and (Select-String -Path "services\api\go.mod" -Pattern "sqlc" -Quiet)) {
        # sqlc generate
        Write-Host "Using sqlc..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            sqlc generate
            Write-Host "sqlc models generated" -ForegroundColor Green
        } finally {
            Pop-Location
        }
    }
    elseif ((Test-Path "services\api\sqlalchemy.py") -or (Test-Path "services\api\models.py")) {
        # SQLAlchemy/Alembic autogenerate
        Write-Host "Using Alembic autogenerate..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            alembic revision --autogenerate -m "Auto-generated migration"
            Write-Host "Migration generated" -ForegroundColor Green
        } finally {
            Pop-Location
        }
    }
    elseif ((Get-Command "diesel" -ErrorAction SilentlyContinue) -and (Test-Path "services\api\diesel.toml")) {
        # Diesel (Rust)
        Write-Host "Using Diesel..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            diesel print-schema | Out-File -FilePath "src\schema.rs" -Encoding UTF8
            Write-Host "Diesel schema generated" -ForegroundColor Green
        } finally {
            Pop-Location
        }
    }
    elseif (Test-Path "services\api\ent\generate.go") {
        # Ent (Go)
        Write-Host "Using Ent..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            go generate .\ent
            Write-Host "Ent models generated" -ForegroundColor Green
        } finally {
            Pop-Location
        }
    }
    else {
        Write-Host "Warning: No schema generation tool detected" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Supported tools:" -ForegroundColor Yellow
        Write-Host "  - Prisma (prisma\schema.prisma)" -ForegroundColor Yellow
        Write-Host "  - sqlc (Go)" -ForegroundColor Yellow
        Write-Host "  - SQLAlchemy/Alembic (Python)" -ForegroundColor Yellow
        Write-Host "  - Diesel (Rust)" -ForegroundColor Yellow
        Write-Host "  - Ent (Go)" -ForegroundColor Yellow
        exit 1
    }

    Write-Host "Generation completed successfully!" -ForegroundColor Green
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
    exit 1
}
