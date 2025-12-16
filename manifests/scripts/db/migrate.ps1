# migrate.ps1 - Run database migrations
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

Write-Host "Running database migrations..." -ForegroundColor Cyan

try {
    # Determine migration tool based on what's available
    if ((Test-Path "services\api\package.json") -and (Select-String -Path "services\api\package.json" -Pattern "prisma" -Quiet)) {
        # Prisma migrations
        Write-Host "Using Prisma..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            npm run prisma:migrate:dev
        } finally {
            Pop-Location
        }
    }
    elseif ((Test-Path "services\api\go.mod") -and (Select-String -Path "services\api\go.mod" -Pattern "golang-migrate" -Quiet)) {
        # golang-migrate
        Write-Host "Using golang-migrate..." -ForegroundColor Yellow
        $dbUrl = "postgres://$env:DB_USER:$env:DB_PASSWORD@$env:DB_HOST:$env:DB_PORT/$($env:DB_NAME)?sslmode=disable"
        migrate -path "services\api\migrations" -database $dbUrl up
    }
    elseif (Test-Path "services\api\alembic.ini") {
        # Alembic migrations (Python)
        Write-Host "Using Alembic..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            alembic upgrade head
        } finally {
            Pop-Location
        }
    }
    elseif (Test-Path "services\api\mix.exs") {
        # Ecto migrations (Elixir)
        Write-Host "Using Ecto..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            mix ecto.migrate
        } finally {
            Pop-Location
        }
    }
    elseif (Test-Path "services\api\db\migrations") {
        # Rails-style migrations
        Write-Host "Using Rails migrations..." -ForegroundColor Yellow
        Push-Location "services\api"
        try {
            bundle exec rails db:migrate
        } finally {
            Pop-Location
        }
    }
    else {
        # Generic SQL migrations
        Write-Host "Running SQL migrations..." -ForegroundColor Yellow
        if (Test-Path "services\api\migrations") {
            $migrations = Get-ChildItem "services\api\migrations\*.sql" -ErrorAction SilentlyContinue
            if ($migrations) {
                $env:PGPASSWORD = $env:DB_PASSWORD
                foreach ($migration in $migrations) {
                    Write-Host "  Applying $($migration.Name)..." -ForegroundColor Gray
                    psql -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER -d $env:DB_NAME -f $migration.FullName
                    if ($LASTEXITCODE -ne 0) {
                        throw "Migration failed: $($migration.Name)"
                    }
                }
            } else {
                Write-Host "Warning: No SQL migration files found" -ForegroundColor Yellow
            }
        } else {
            Write-Host "Warning: No migrations directory found" -ForegroundColor Yellow
            Write-Host "   Expected: services\api\migrations\" -ForegroundColor Yellow
            exit 1
        }
    }

    Write-Host "Migrations completed successfully!" -ForegroundColor Green
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
    exit 1
}
