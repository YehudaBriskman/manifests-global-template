# download.ps1 - Download/backup database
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

# Create backups directory if it doesn't exist
$BackupDir = Join-Path $ScriptDir "backups"
if (-not (Test-Path $BackupDir)) {
    New-Item -ItemType Directory -Path $BackupDir | Out-Null
}

# Generate timestamp
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$BackupFile = Join-Path $BackupDir "$($env:DB_NAME)_$Timestamp.sql"

Write-Host "Downloading database backup..." -ForegroundColor Cyan
Write-Host "   Database: $env:DB_NAME" -ForegroundColor Gray
Write-Host "   Host: $env:DB_HOST`:$env:DB_PORT" -ForegroundColor Gray
Write-Host "   Output: $BackupFile" -ForegroundColor Gray
Write-Host ""

try {
    # Create backup
    $env:PGPASSWORD = $env:DB_PASSWORD
    pg_dump -h $env:DB_HOST `
            -p $env:DB_PORT `
            -U $env:DB_USER `
            -d $env:DB_NAME `
            --no-owner `
            --no-acl `
            -F p `
            -f $BackupFile

    if ($LASTEXITCODE -ne 0) {
        throw "pg_dump failed"
    }

    # Compress the backup
    Write-Host "Compressing backup..." -ForegroundColor Cyan

    # Use PowerShell compression (available in PowerShell 7+)
    $BackupFileGz = "$BackupFile.gz"

    # Read file and compress using GZipStream
    $inputFile = [System.IO.File]::OpenRead($BackupFile)
    $outputFile = [System.IO.File]::Create($BackupFileGz)
    $gzipStream = New-Object System.IO.Compression.GZipStream($outputFile, [System.IO.Compression.CompressionMode]::Compress)

    try {
        $inputFile.CopyTo($gzipStream)
    }
    finally {
        $gzipStream.Close()
        $outputFile.Close()
        $inputFile.Close()
    }

    # Remove uncompressed file
    Remove-Item $BackupFile

    # Get file size
    $Size = (Get-Item $BackupFileGz).Length
    $SizeFormatted = if ($Size -gt 1MB) {
        "{0:N2} MB" -f ($Size / 1MB)
    } elseif ($Size -gt 1KB) {
        "{0:N2} KB" -f ($Size / 1KB)
    } else {
        "$Size bytes"
    }

    Write-Host ""
    Write-Host "Backup completed successfully!" -ForegroundColor Green
    Write-Host "   File: $BackupFileGz" -ForegroundColor Gray
    Write-Host "   Size: $SizeFormatted" -ForegroundColor Gray
    Write-Host ""
    Write-Host "To restore this backup, run:" -ForegroundColor Gray
    Write-Host "   .\manifests\scripts\db\restore.ps1 `"$BackupFileGz`"" -ForegroundColor Gray
    Write-Host ""

    # Clean up old backups (keep last 10)
    Write-Host "Cleaning up old backups (keeping last 10)..." -ForegroundColor Cyan
    $oldBackups = Get-ChildItem $BackupDir -Filter "*.sql.gz" |
                  Sort-Object LastWriteTime -Descending |
                  Select-Object -Skip 10

    if ($oldBackups) {
        $oldBackups | ForEach-Object {
            Remove-Item $_.FullName
            Write-Host "   Removed: $($_.Name)" -ForegroundColor Gray
        }
    }

    Write-Host "Cleanup completed!" -ForegroundColor Green
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
    # Clean up incomplete backup
    if (Test-Path $BackupFile) {
        Remove-Item $BackupFile -ErrorAction SilentlyContinue
    }
    if (Test-Path $BackupFileGz) {
        Remove-Item $BackupFileGz -ErrorAction SilentlyContinue
    }
    exit 1
}
