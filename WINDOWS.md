# Windows Setup Guide

Complete guide for using the Manifests Portable Complete project on Windows.

## Prerequisites

### Required Software

1. **PowerShell 7+** (Required)
   ```powershell
   # Check your PowerShell version
   $PSVersionTable.PSVersion

   # Should show 7.0 or higher
   ```

   **Installation:**
   - Download from: https://github.com/PowerShell/PowerShell/releases
   - Or use winget: `winget install Microsoft.PowerShell`
   - Or use Chocolatey: `choco install powershell-core`

2. **Docker Desktop** (Required)
   - Download from: https://www.docker.com/products/docker-desktop
   - Enable WSL2 backend (recommended)
   - Ensure Docker is running before using database commands

3. **Git for Windows** (Required)
   - Download from: https://git-scm.com/download/win
   - During installation, select "Git from the command line and also from 3rd-party software"

4. **PostgreSQL Client Tools** (Required for database commands)
   - **Option A**: Install PostgreSQL for Windows
     - Download from: https://www.postgresql.org/download/windows/
     - During installation, ensure "Command Line Tools" is selected
     - Add `C:\Program Files\PostgreSQL\15\bin` to your PATH

   - **Option B**: Use Docker-based PostgreSQL (alternative)
     - The database runs in Docker
     - You can use `docker exec` to run psql commands

5. **Tilt** (Required for development environment)
   ```powershell
   # Install via PowerShell
   iex ((new-object net.webclient).DownloadString('https://raw.githubusercontent.com/tilt-dev/tilt/master/scripts/install.ps1'))
   ```

   Or download from: https://docs.tilt.dev/install.html

### Optional but Recommended

- **Windows Terminal** - Better terminal experience
  - Install from Microsoft Store or `winget install Microsoft.WindowsTerminal`

- **VSCode** - Great editor with PowerShell support
  - Download from: https://code.visualstudio.com/

## Quick Start (30 seconds)

Open PowerShell 7 and run:

```powershell
# 1. Run interactive setup
.\setup.ps1

# 2. Clone all repositories and install dependencies
.\make.ps1 setup

# 3. Start development environment
.\make.ps1 up
```

Done! Your entire stack is running.

## Detailed Setup

### Step 1: Initial Configuration

Run the interactive setup script:

```powershell
.\setup.ps1
```

This will prompt you for:
- Project name
- Services list
- Database configuration
- Service ports
- Docker registry

The script will create:
- `manifests/config/project.config` - Main configuration file
- `.env.tilt` - Tilt environment variables
- `.gitignore` - Git ignore patterns

### Step 2: Verify Environment

Check that all required tools are installed:

```powershell
# PowerShell version (should be 7+)
$PSVersionTable.PSVersion

# Docker
docker --version
docker ps

# Git
git --version

# PostgreSQL client tools
psql --version
pg_dump --version

# Tilt
tilt version
```

### Step 3: Clone Repositories

Clone all service repositories defined in your config:

```powershell
.\make.ps1 setup
```

This will:
1. Clone all repositories from your Git organization
2. Install dependencies for each service (npm, Go, Python, etc.)
3. Copy environment templates

### Step 4: Start Development

Start the development environment:

```powershell
.\make.ps1 up
```

Open Tilt UI at: http://localhost:10350

## Common Commands

### Development

```powershell
# Start Tilt development environment
.\make.ps1 up

# Stop Tilt
.\make.ps1 down

# Restart Tilt
.\make.ps1 restart
```

### Database

```powershell
# Run migrations
.\make.ps1 db-migrate

# Seed database
.\make.ps1 db-seed

# Reset database (drop, create, migrate, seed)
.\make.ps1 db-reset

# Backup database
.\make.ps1 db-backup

# Restore from backup
.\make.ps1 db-restore

# Generate schema/models
.\make.ps1 db-generate

# Wipe all tables
.\make.ps1 db-wipe
```

### Docker

```powershell
# Start database only
.\make.ps1 docker-db

# Start all services
.\make.ps1 docker-all

# Stop all containers
.\make.ps1 docker-stop

# View logs
.\make.ps1 docker-logs
```

### Git Operations

```powershell
# Sync all repositories (pull latest)
.\make.ps1 git-sync

# Check status of all repositories
.\make.ps1 git-status
```

### Maintenance

```powershell
# Install/update dependencies
.\make.ps1 install

# Clean build artifacts
.\make.ps1 clean

# Run linters
.\make.ps1 lint

# Run tests
.\make.ps1 test
```

### Help

```powershell
# Show all available commands
.\make.ps1 help
```

## Direct Script Execution

You can also run scripts directly:

```powershell
# Database scripts
.\manifests\scripts\db\migrate.ps1
.\manifests\scripts\db\seed.ps1
.\manifests\scripts\db\reset.ps1

# Git scripts
.\manifests\scripts\git\clone-all.ps1
.\manifests\scripts\git\sync-all.ps1
.\manifests\scripts\git\status-all.ps1
.\manifests\scripts\git\setup-all.ps1

# Utility scripts
.\show-structure.ps1
```

## File Paths on Windows

All scripts use forward slashes (`/`) in configuration files, which work correctly on Windows:

```bash
# This works on Windows too!
PATH=services/api
```

When editing config files, you can use either:
- `services/api` (works everywhere)
- `services\api` (Windows only)

We recommend using forward slashes for cross-platform compatibility.

## Troubleshooting

### PowerShell Execution Policy

If you get "script cannot be loaded because running scripts is disabled":

```powershell
# Check current policy
Get-ExecutionPolicy

# Set policy for current user (recommended)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Or for current session only
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
```

### Docker Not Running

```powershell
# Check if Docker is running
docker ps

# If error, start Docker Desktop
# Wait for Docker to fully start (check system tray icon)
```

### PostgreSQL Tools Not Found

If `psql` or `pg_dump` commands are not found:

**Option 1**: Add PostgreSQL to PATH
```powershell
# Add to your PowerShell profile
$env:Path += ";C:\Program Files\PostgreSQL\15\bin"

# Or add permanently via System Properties > Environment Variables
```

**Option 2**: Use Docker-based psql
```powershell
# Instead of: psql -h localhost -U postgres
# Use:
docker exec -it postgres psql -U postgres
```

### Port Already in Use

Check what's using the port:

```powershell
# Check port 8080
Get-NetTCPConnection -LocalPort 8080 -State Listen

# Find the process
Get-Process -Id (Get-NetTCPConnection -LocalPort 8080).OwningProcess

# Stop the process or change port in project.config
```

### Database Connection Failed

```powershell
# 1. Ensure Docker is running
docker ps

# 2. Start database
.\make.ps1 docker-db

# 3. Wait a few seconds for database to start

# 4. Test connection
docker exec -it postgres psql -U postgres -c "SELECT version();"
```

### Permission Denied

If you get permission errors:

```powershell
# Run PowerShell as Administrator
# Right-click PowerShell icon > "Run as Administrator"
```

### Tilt Not Finding Services

```powershell
# Verify services directory exists
Get-ChildItem services

# Check Tiltfile
.\make.ps1 up

# View Tilt diagnostics
tilt doctor
```

### Line Endings Issues

If scripts fail with strange errors, it might be line endings:

```powershell
# Configure Git to handle line endings
git config --global core.autocrlf true

# Re-clone the repository
```

### Colored Output Not Showing

If you don't see colors in PowerShell:

```powershell
# Use Windows Terminal (recommended)
# Or configure PowerShell colors:
Set-PSReadLineOption -Colors @{ Command = 'Green'; Parameter = 'Cyan' }
```

## Environment Variables

### Loading .env Files

PowerShell scripts automatically load variables from:
1. `manifests/config/project.config`
2. `.env.tilt` (if it exists)
3. Service-specific `.env` files

To manually load variables:

```powershell
# Load from .env.tilt
Get-Content .env.tilt | ForEach-Object {
    if ($_ -match '^([^=]+)=(.*)$') {
        $name = $matches[1]
        $value = $matches[2]
        Set-Item -Path "env:$name" -Value $value
    }
}
```

### Setting Environment Variables

```powershell
# For current session
$env:DB_NAME = "my_database"

# For all PowerShell sessions (permanent)
[System.Environment]::SetEnvironmentVariable('DB_NAME', 'my_database', 'User')
```

## IDE Integration

### Visual Studio Code

1. Install PowerShell extension
2. Set default shell to PowerShell 7:
   - Press `Ctrl+Shift+P`
   - Type "Terminal: Select Default Profile"
   - Choose "PowerShell 7"

3. Recommended settings.json:
```json
{
  "terminal.integrated.defaultProfile.windows": "PowerShell",
  "powershell.powerShellDefaultVersion": "PowerShell 7",
  "files.eol": "\n"
}
```

### JetBrains IDEs (WebStorm, GoLand, etc.)

1. Settings > Tools > Terminal
2. Shell path: `C:\Program Files\PowerShell\7\pwsh.exe`

## Performance Tips

### Speed Up Docker

```powershell
# Use WSL2 backend (faster)
# Docker Desktop > Settings > General > Use WSL2 based engine

# Allocate more resources
# Docker Desktop > Settings > Resources
# Increase CPU, Memory, Swap
```

### Speed Up Git Operations

```powershell
# Enable Git credential caching
git config --global credential.helper wincred

# Enable Git parallel operations
git config --global submodule.fetchJobs 4
```

### Speed Up PowerShell

```powershell
# Add to your profile ($PROFILE)
# Disable unnecessary modules
$PSModuleAutoLoadingPreference = 'ModuleQualified'

# Use Scoop for faster package management
irm get.scoop.sh | iex
```

## Differences from Linux/Mac

### Path Separators
- Config files use `/` (works on Windows)
- PowerShell scripts use `Join-Path` for compatibility

### Case Sensitivity
- Windows is case-insensitive for files
- Git repositories preserve case
- Be careful with file renames

### Line Endings
- Windows uses CRLF (`\r\n`)
- Linux uses LF (`\n`)
- Git handles this automatically with `core.autocrlf`

### Commands
- Use `.\make.ps1` instead of `make`
- Use `.\script.ps1` instead of `./script.sh`
- Use PowerShell cmdlets instead of Unix commands

## Best Practices

### Running Scripts

Always run scripts from the project root:

```powershell
# Good
cd C:\_projects\my-project
.\make.ps1 up

# Avoid
cd manifests\scripts\db
.\migrate.ps1  # May not find config file
```

### Updating Scripts

If you modify PowerShell scripts:

```powershell
# No need to chmod +x on Windows
# Scripts are executable by default in PowerShell
```

### Committing Changes

```powershell
# Don't commit these files
.env
.env.tilt
.env.local
*.log

# Do commit these files
manifests/config/project.config
*.ps1
*.sh
```

## Getting Help

### Show Available Commands

```powershell
# Show all make.ps1 commands
.\make.ps1 help

# Get help for a specific script
Get-Help .\manifests\scripts\db\migrate.ps1

# View script content
Get-Content .\manifests\scripts\db\migrate.ps1
```

### Project Structure

```powershell
# Show project structure
.\show-structure.ps1
```

### Logs and Debugging

```powershell
# View Docker logs
docker logs postgres
docker logs <container-name>

# View Tilt logs
# Open http://localhost:10350 and check logs per service

# Enable verbose PowerShell output
$VerbosePreference = "Continue"
.\make.ps1 db-migrate
```

## Next Steps

After setup:

1. Review `.env.tilt` and update as needed
2. Check service-specific `.env` files
3. Run `.\make.ps1 up` to start development
4. Open Tilt UI at http://localhost:10350
5. Access your services at configured ports

## Additional Resources

- [Main README](README.md) - Project overview
- [Usage Guide](USAGE_GUIDE.md) - Detailed usage
- [Cross-Platform Plan](CROSS_PLATFORM_PLAN.md) - Implementation details
- [PowerShell Documentation](https://docs.microsoft.com/en-us/powershell/)
- [Docker Desktop Docs](https://docs.docker.com/desktop/windows/)
- [Tilt Documentation](https://docs.tilt.dev/)

## Support

For Windows-specific issues:
1. Check this troubleshooting section
2. Verify all prerequisites are installed
3. Check PowerShell version (`$PSVersionTable.PSVersion`)
4. Ensure Docker Desktop is running
5. Review error messages carefully

For general project issues, see the main [README](README.md) and [USAGE_GUIDE](USAGE_GUIDE.md).
