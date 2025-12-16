# restore.ps1 - Restore database from backup
# PowerShell 7+ version

param(
    [Parameter(Position=0)]
    [string]$BackupFile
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

# Check if backup file is provided
if (-not $BackupFile) {
    Write-Host "Error: No backup file specified" -ForegroundColor Red
    Write-Host ""
    Write-Host "Usage: .\restore.ps1 <backup_file>" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Available backups:" -ForegroundColor Yellow
    $BackupDir = Join-Path $ScriptDir "backups"
    if (Test-Path $BackupDir) {
        $backups = Get-ChildItem $BackupDir -Filter "*.sql.gz" | Sort-Object LastWriteTime -Descending
        if ($backups) {
            $backups | ForEach-Object {
                $size = if ($_.Length -gt 1MB) {
                    "{0:N2} MB" -f ($_.Length / 1MB)
                } elseif ($_.Length -gt 1KB) {
                    "{0:N2} KB" -f ($_.Length / 1KB)
                } else {
                    "$($_.Length) bytes"
                }
                Write-Host "  $($_.Name) - $size - $($_.LastWriteTime)" -ForegroundColor Gray
            }
        } else {
            Write-Host "  (no backups found)" -ForegroundColor Gray
        }
    } else {
        Write-Host "  (no backups directory found)" -ForegroundColor Gray
    }
    exit 1
}

# Check if file exists
if (-not (Test-Path $BackupFile)) {
    Write-Host "Error: Backup file not found: $BackupFile" -ForegroundColor Red
    exit 1
}

Write-Host "WARNING: This will REPLACE ALL DATA in the database!" -ForegroundColor Red
Write-Host "   Database: $env:DB_NAME" -ForegroundColor Yellow
Write-Host "   Host: $env:DB_HOST`:$env:DB_PORT" -ForegroundColor Yellow
Write-Host "   Backup: $BackupFile" -ForegroundColor Yellow
Write-Host ""

$confirmation = Read-Host "Are you sure you want to continue? (yes/no)"
if ($confirmation -ne "yes") {
    Write-Host "Restore cancelled" -ForegroundColor Yellow
    exit 1
}

Write-Host "Restoring database from backup..." -ForegroundColor Cyan

try {
    $env:PGPASSWORD = $env:DB_PASSWORD

    # Drop and recreate database
    Write-Host "Dropping existing database..." -ForegroundColor Cyan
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

    # Restore from backup
    Write-Host "Restoring data..." -ForegroundColor Cyan

    if ($BackupFile -like "*.gz") {
        # Decompress and restore
        $inputFile = [System.IO.File]::OpenRead($BackupFile)
        $gzipStream = New-Object System.IO.Compression.GZipStream($inputFile, [System.IO.Compression.CompressionMode]::Decompress)

        try {
            # Create a temporary file for the decompressed SQL
            $tempSqlFile = [System.IO.Path]::GetTempFileName()
            $outputStream = [System.IO.File]::Create($tempSqlFile)

            try {
                $gzipStream.CopyTo($outputStream)
            }
            finally {
                $outputStream.Close()
            }

            # Restore from temporary SQL file
            Get-Content $tempSqlFile | psql -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER -d $env:DB_NAME

            if ($LASTEXITCODE -ne 0) {
                throw "Failed to restore database"
            }

            # Clean up temp file
            Remove-Item $tempSqlFile -ErrorAction SilentlyContinue
        }
        finally {
            $gzipStream.Close()
            $inputFile.Close()
        }
    }
    else {
        # Restore from uncompressed SQL file
        Get-Content $BackupFile | psql -h $env:DB_HOST -p $env:DB_PORT -U $env:DB_USER -d $env:DB_NAME

        if ($LASTEXITCODE -ne 0) {
            throw "Failed to restore database"
        }
    }

    Write-Host ""
    Write-Host "Database restored successfully!" -ForegroundColor Green
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
    exit 1
}
