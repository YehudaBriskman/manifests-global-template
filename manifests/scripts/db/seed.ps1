# seed.ps1 - Seed database with initial data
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

Write-Host "Seeding database..." -ForegroundColor Cyan

try {
    # Check for seed files in different formats
    if ((Test-Path "services\api\prisma\seed.ts") -or (Test-Path "services\api\prisma\seed.js")) {
        # Prisma seed
        Write-Host "Using Prisma seed..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            # Try npm run first, fallback to npx
            $npmScriptExists = $false
            if (Test-Path "package.json") {
                $packageJson = Get-Content "package.json" | ConvertFrom-Json
                if ($packageJson.scripts."prisma:seed") {
                    $npmScriptExists = $true
                }
            }

            if ($npmScriptExists) {
                npm run prisma:seed
            } else {
                npx prisma db seed
            }
        } finally {
            Pop-Location
        }
    }
    elseif (Test-Path "services\api\seeds\seed.go") {
        # Go seed
        Write-Host "Using Go seed..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            go run seeds\seed.go
        } finally {
            Pop-Location
        }
    }
    elseif (Test-Path "services\api\seeds.py") {
        # Python seed
        Write-Host "Using Python seed..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            python seeds.py
        } finally {
            Pop-Location
        }
    }
    elseif (Test-Path "services\api\priv\repo\seeds.exs") {
        # Elixir seed
        Write-Host "Using Elixir seed..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            mix run priv\repo\seeds.exs
        } finally {
            Pop-Location
        }
    }
    elseif (Test-Path "services\api\db\seeds.rb") {
        # Rails seed
        Write-Host "Using Rails seed..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            bundle exec rails db:seed
        } finally {
            Pop-Location
        }
    }
    elseif (Test-Path "services\api\seeds") {
        # SQL seed files
        Write-Host "Running SQL seed files..." -ForegroundColor Yellow
        $seedFiles = Get-ChildItem "services\api\seeds\*.sql" -ErrorAction SilentlyContinue
        if ($seedFiles) {
            $env:PGPASSWORD = $env:DB_PASSWORD
            foreach ($seedFile in $seedFiles) {
                Write-Host "  Loading $($seedFile.Name)..." -ForegroundColor Gray
                psql -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER -d $env:DB_NAME -f $seedFile.FullName
                if ($LASTEXITCODE -ne 0) {
                    throw "Seed failed: $($seedFile.Name)"
                }
            }
        } else {
            Write-Host "Warning: No SQL seed files found in services\api\seeds\" -ForegroundColor Yellow
        }
    }
    else {
        Write-Host "Warning: No seed files found" -ForegroundColor Yellow
        Write-Host "   Create one of:" -ForegroundColor Yellow
        Write-Host "   - services\api\prisma\seed.ts" -ForegroundColor Yellow
        Write-Host "   - services\api\seeds\seed.go" -ForegroundColor Yellow
        Write-Host "   - services\api\seeds.py" -ForegroundColor Yellow
        Write-Host "   - services\api\seeds\*.sql" -ForegroundColor Yellow
        exit 1
    }

    Write-Host "Database seeded successfully!" -ForegroundColor Green
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
    exit 1
}
