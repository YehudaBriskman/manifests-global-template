# 🚀 Portable Manifests Folder

A **complete, reusable development environment** that you can take from project to project with **minimal editing**.

## ✨ What's Included

- 🎯 **Tilt Configuration** - Hot-reloading development environment
- 🐳 **Docker Compose** - Database and full-stack configurations  
- 🗄️ **Database Scripts** - Migrate, seed, reset, backup, restore, wipe
- 📦 **Git Scripts** - Clone all services, sync, setup, status
- 🔧 **Environment Templates** - For Tilt and all services
- 🚢 **CI/CD Configs** - GitHub Actions and GitLab CI ready
- 📋 **Makefile** - Common commands at your fingertips
- ⚡ **Setup Script** - Interactive project configuration

## 🎯 Philosophy

**Edit ONE file, everything else adapts.**

All configurations read from `manifests/config/project.config`. Change your project name, database settings, or services list in one place, and everything updates automatically.

## ⚡ Quick Start (30 seconds)

```bash
# 1. Run interactive setup
./setup.sh

# 2. Clone all repositories and install dependencies
make setup

# 3. Start development environment
make up
```

Done! Your entire stack is running with hot-reload, database, and all services.

### 💻 Windows Quick Start (30 seconds)

```powershell
# 1. Run interactive setup
.\setup.ps1

# 2. Clone all repositories and install dependencies
.\make.ps1 setup

# 3. Start development environment
.\make.ps1 up
```

Done! See [WINDOWS.md](WINDOWS.md) for complete Windows setup guide.

## 📋 Moving to a New Project

### Option 1: Interactive (Recommended)
```bash
./setup.sh
```

### Option 2: Manual
Edit `manifests/config/project.config`:
```bash
PROJECT_NAME=my-new-project
SERVICES="api worker frontend"
GIT_ORG=github.com/mycompany
DB_NAME=my_new_project_db
# ... update other values
```

**That's it!** Everything else auto-configures.

## 📁 Project Structure

```
manifests/
├── config/
│   └── project.config          ⭐ THE ONE FILE TO EDIT
├── tilt/                       Tilt configuration
├── docker/                     Docker Compose files
├── scripts/
│   ├── db/                    Database management (7 scripts)
│   └── git/                   Git operations (4 scripts)
├── env/                        Environment templates
└── ci/                         CI/CD configurations
```

View full structure: `./show-structure.sh`

## 🛠️ Common Commands

```bash
# See all commands
make help

# Development
make up              # Start Tilt
make down            # Stop Tilt
make restart         # Restart Tilt

# Database
make db-migrate      # Run migrations
make db-seed         # Seed data
make db-reset        # Drop, create, migrate, seed
make db-backup       # Create backup
make db-generate     # Generate schema/models

# Docker
make docker-db       # Start database only
make docker-all      # Start all services
make docker-stop     # Stop all containers

# Git
make git-sync        # Pull latest for all services
make git-status      # Check status of all repos

# Testing
make lint            # Lint all services
make test            # Test all services
```

### Windows PowerShell Commands

```powershell
# See all commands
.\make.ps1 help

# Development
.\make.ps1 up              # Start Tilt
.\make.ps1 down            # Stop Tilt
.\make.ps1 restart         # Restart Tilt

# Database
.\make.ps1 db-migrate      # Run migrations
.\make.ps1 db-seed         # Seed data
.\make.ps1 db-reset        # Drop, create, migrate, seed
.\make.ps1 db-backup       # Create backup

# Docker
.\make.ps1 docker-db       # Start database only
.\make.ps1 docker-all      # Start all services

# Git
.\make.ps1 git-sync        # Pull latest for all services
.\make.ps1 git-status      # Check status of all repos
```

## 📚 What Each Component Does

### Tilt (`tilt/`)
- **Main Tiltfile**: Orchestrates your development environment
- **Extensions**: Reusable helper functions
- **Dependencies**: Script to install Tilt extensions

### Docker (`docker/`)
- **docker-compose.db.yml**: Just PostgreSQL + Redis (for Tilt dev)
- **docker-compose.yml**: Full stack with all services

### Database Scripts (`scripts/db/`)
1. **migrate.sh** - Run migrations (supports Prisma, golang-migrate, Alembic, etc.)
2. **seed.sh** - Seed database with initial data
3. **reset.sh** - Nuclear option: drop, create, migrate, seed
4. **wipe.sh** - Remove all tables (keeps database)
5. **generate.sh** - Generate schema/models
6. **download.sh** - Backup database to file
7. **restore.sh** - Restore from backup

### Git Scripts (`scripts/git/`)
1. **clone-all.sh** - Clone all service repositories
2. **sync-all.sh** - Pull latest changes for all repos
3. **setup-all.sh** - Install dependencies for all services
4. **status-all.sh** - Check git status across all repos

### Environment Templates (`env/`)
- `.env.tilt.example` - Tilt development settings
- `.env.api.example` - API service configuration
- `.env.frontend.example` - Frontend configuration
- `.env.worker.example` - Worker configuration

### CI/CD (`ci/`)
- **github-actions.yml** - Complete GitHub Actions workflow
  - Tests all services
  - Builds Docker images
  - Deploys to staging/production
- **gitlab-ci.yml** - Complete GitLab CI configuration
  - Parallel testing
  - Docker builds
  - Automated deployments

## 🎨 Customization Examples

### Adding a New Service

1. Update `project.config`:
```bash
SERVICES="api worker frontend admin"  # Added 'admin'
```

2. Done! Scripts automatically handle the new service.

### Changing Database to MySQL

```bash
# In project.config
DB_DOCKER_IMAGE=mysql:8

# Update docker-compose.db.yml environment variables
```

### Adding a New Database Script

```bash
# Create new script
cp manifests/scripts/db/migrate.sh manifests/scripts/db/my-script.sh

# Edit it for your needs

# Add to Makefile
db-custom:
    ./manifests/scripts/db/my-script.sh
```

## 🔥 Features

### Automatic Detection
Scripts automatically detect and handle:
- **Node.js** (npm, package.json)
- **Go** (go.mod, golang-migrate)
- **Python** (requirements.txt, Alembic)
- **Rust** (Cargo.toml)
- **Elixir** (mix.exs, Ecto)
- **Ruby** (Gemfile, Rails)

### Smart Defaults
- ✅ Hot-reload enabled by default
- ✅ Debug mode in development
- ✅ Automatic healthchecks
- ✅ Proper error handling
- ✅ Colored output

### Multi-Environment Support
- Development (hot-reload, debug logs)
- Staging (test with production-like setup)
- Production (optimized builds, monitoring)

## 📖 Documentation

- **[USAGE_GUIDE.md](USAGE_GUIDE.md)** - Complete usage guide
- **[manifests/README.md](manifests/README.md)** - Folder overview
- **[manifests/docker/README.md](manifests/docker/README.md)** - Docker setup
- **[manifests/env/README.md](manifests/env/README.md)** - Environment variables

## 🎓 Examples

### Daily Workflow
```bash
# Morning: sync all repos
make git-sync

# Start working
make up

# Database changes? Reset it
make db-reset

# Done for the day
make down
```

### New Team Member Onboarding
```bash
git clone <your-repo>
cd <your-repo>
./setup.sh          # Interactive configuration
make setup          # Clone repos & install deps
make up             # Start development
```

### Switching Projects
```bash
cd new-project/
./setup.sh          # Configure for new project
make setup          # Clone new project repos
make up             # Start new project
```

## 🤝 Best Practices

### ✅ Do This
- Commit the entire `manifests/` folder
- Keep `project.config` updated
- Use `.example` files for templates
- Document custom scripts

### ❌ Don't Do This
- Commit `.env` or `.env.tilt` files
- Hardcode values (use `project.config`)
- Skip the setup script
- Store secrets in configs

## 🆘 Troubleshooting

### Port Conflicts
```bash
# Check what's using the port
lsof -i :8080

# Change in project.config
API_PORT=8081
```

### Database Connection Issues
```bash
# Start database
make docker-db

# Verify it's running
docker ps | grep postgres

# Test connection
psql -h localhost -p 5432 -U postgres
```

### Tilt Not Finding Services
```bash
# Verify structure
ls -la services/

# Check Tiltfile
tilt doctor
```

More troubleshooting: See [USAGE_GUIDE.md](USAGE_GUIDE.md#troubleshooting)

## 🎯 Design Principles

1. **Minimal Editing** - Change one file, everything adapts
2. **Portable** - Works on macOS, Linux, and Windows (native or WSL)
3. **Flexible** - Supports multiple languages and frameworks
4. **Documented** - Clear README files everywhere
5. **Tested** - Scripts handle edge cases
6. **Secure** - Never commit secrets
7. **Cross-Platform** - Dual bash (.sh) and PowerShell (.ps1) scripts

## 📦 Requirements

### Linux / macOS
- **Tilt** - `brew install tilt` (macOS) or [install script](https://docs.tilt.dev/install.html)
- **Docker** - [Docker Desktop](https://www.docker.com/products/docker-desktop)
- **Make** - Usually pre-installed
- **Git** - Usually pre-installed

### Windows
- **PowerShell 7+** - [Install from GitHub](https://github.com/PowerShell/PowerShell/releases)
- **Tilt** - [Install guide](https://docs.tilt.dev/install.html)
- **Docker Desktop** - [Download](https://www.docker.com/products/docker-desktop)
- **Git for Windows** - [Download](https://git-scm.com/download/win)
- **PostgreSQL Client Tools** - For database commands

See [WINDOWS.md](WINDOWS.md) for detailed Windows setup instructions.

### Optional but recommended
- **kubectl** - For Kubernetes deployments
- **psql** - For database debugging

## 🚀 What's Next?

After setup:

1. ✅ Review and update `.env.tilt`
2. ✅ Check service-specific `.env` files
3. ✅ Run `make up` to start development
4. ✅ Open Tilt UI at http://localhost:10350
5. ✅ Access your services at their configured ports

## 🌟 Tips & Tricks

```bash
# Watch database logs in real-time
docker logs -f $(docker ps -q -f name=postgres)

# Quick database reset with auto-confirm
./manifests/scripts/db/reset.sh --force

# Check git status across all services
make git-status

# Backup before making major changes
make db-backup
```

## 📞 Support

- Read the [USAGE_GUIDE.md](USAGE_GUIDE.md)
- Run `make help` for commands
- Check individual README files
- Review script comments

## 📄 License

This manifests folder is designed to be copied and customized for your projects. Use it freely!

---

**Remember:** The goal is to copy this folder to new projects and edit just `manifests/config/project.config`. Everything else should just work! ✨
