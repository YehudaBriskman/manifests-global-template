# 📑 Complete File Index

## 📖 Documentation Files

### Start Here
- **README.md** - Main overview and quick start guide
- **QUICK_REFERENCE.md** - One-page cheat sheet for common tasks
- **USAGE_GUIDE.md** - Complete usage documentation with examples
- **MIGRATION_CHECKLIST.md** - Step-by-step checklist for new projects

### Component Documentation
- **manifests/README.md** - Overview of manifests folder structure
- **manifests/docker/README.md** - Docker setup and troubleshooting
- **manifests/env/README.md** - Environment variables guide

## 🔧 Configuration Files

### Core Configuration
- **manifests/config/project.config** - ⭐ THE MAIN CONFIG FILE - Edit this for new projects
- **.env.tilt** - Tilt development environment (created from template, not committed)

### Environment Templates
- **manifests/env/.env.tilt.example** - Template for Tilt environment
- **manifests/env/.env.api.example** - Template for API service
- **manifests/env/.env.frontend.example** - Template for frontend service
- **manifests/env/.env.worker.example** - Template for worker service

## 🎯 Tilt Files

- **Tiltfile** - Main Tilt configuration (project root)
- **manifests/tilt/extensions.tilt** - Reusable Tilt helper functions
- **manifests/tilt/tilt_dependencies.sh** - Script to install Tilt extensions

## 🐳 Docker Files

- **manifests/docker/docker-compose.db.yml** - Database services only (PostgreSQL, Redis)
- **manifests/docker/docker-compose.yml** - Full stack with all services

## 📜 Scripts

### Database Scripts (manifests/scripts/db/)
1. **migrate.sh** - Run database migrations (Prisma, golang-migrate, Alembic, etc.)
2. **seed.sh** - Seed database with initial data
3. **reset.sh** - Drop, create, migrate, and seed database
4. **wipe.sh** - Remove all tables from database
5. **generate.sh** - Generate database schema/models
6. **download.sh** - Create database backup
7. **restore.sh** - Restore database from backup

### Git Scripts (manifests/scripts/git/)
1. **clone-all.sh** - Clone all service repositories
2. **sync-all.sh** - Pull latest changes for all services
3. **setup-all.sh** - Install dependencies for all services
4. **status-all.sh** - Check git status across all repositories

### Utility Scripts
- **setup.sh** - Interactive project setup wizard
- **show-structure.sh** - Display project structure

## 🔨 Build Files

- **Makefile** - Common commands and shortcuts

## 🚀 CI/CD Files

- **manifests/ci/github-actions.yml** - GitHub Actions workflow
- **manifests/ci/gitlab-ci.yml** - GitLab CI configuration

## 📊 File Purpose Quick Reference

| File | Purpose | Edit for New Project? |
|------|---------|----------------------|
| `manifests/config/project.config` | Main configuration | ✅ YES - This is the main file |
| `Tiltfile` | Tilt entry point | ❌ No - reads from config |
| `Makefile` | Common commands | ❌ No - works automatically |
| `setup.sh` | Interactive setup | ❌ No - or run to generate config |
| `.env.tilt` | Environment config | ✅ YES - copy from .example |
| Docker compose files | Container setup | ⚠️ Maybe - if customizing services |
| Database scripts | DB operations | ⚠️ Maybe - if custom migrations |
| Git scripts | Repo operations | ❌ No - works automatically |
| CI/CD configs | Pipeline setup | ⚠️ Maybe - if custom deployment |

## 🎯 Typical Editing Workflow

### For a New Project (Minimal Editing)
1. Edit `manifests/config/project.config` (or run `./setup.sh`)
2. Copy `.env.tilt.example` to `.env.tilt` and edit
3. Done! Everything else adapts automatically

### For Customization
1. Start with minimal editing above
2. Add custom scripts to `manifests/scripts/db/` or `manifests/scripts/git/`
3. Update `Makefile` to add shortcuts for custom scripts
4. Modify `docker-compose.yml` if you need different services
5. Update CI/CD configs for your deployment strategy

## 📁 Directory Structure

```
├── README.md                           # Main documentation
├── USAGE_GUIDE.md                     # Complete usage guide
├── MIGRATION_CHECKLIST.md             # New project checklist
├── QUICK_REFERENCE.md                 # One-page cheat sheet
├── Tiltfile                           # Tilt entry point
├── Makefile                           # Common commands
├── setup.sh                           # Interactive setup
├── show-structure.sh                  # Display structure
├── .env.tilt                          # Environment config (not committed)
└── manifests/
    ├── README.md                      # Manifests overview
    ├── config/
    │   └── project.config             # ⭐ Main configuration
    ├── tilt/
    │   ├── extensions.tilt            # Tilt helpers
    │   └── tilt_dependencies.sh       # Install Tilt extensions
    ├── docker/
    │   ├── README.md                  # Docker guide
    │   ├── docker-compose.db.yml      # Database only
    │   └── docker-compose.yml         # Full stack
    ├── scripts/
    │   ├── db/                        # Database management
    │   │   ├── migrate.sh
    │   │   ├── seed.sh
    │   │   ├── reset.sh
    │   │   ├── wipe.sh
    │   │   ├── generate.sh
    │   │   ├── download.sh
    │   │   └── restore.sh
    │   └── git/                       # Git operations
    │       ├── clone-all.sh
    │       ├── sync-all.sh
    │       ├── setup-all.sh
    │       └── status-all.sh
    ├── env/
    │   ├── README.md                  # Environment guide
    │   ├── .env.tilt.example
    │   ├── .env.api.example
    │   ├── .env.frontend.example
    │   └── .env.worker.example
    └── ci/
        ├── github-actions.yml         # GitHub Actions
        └── gitlab-ci.yml              # GitLab CI
```

## 🔍 How to Find What You Need

**Want to...** | **Look at...**
---|---
Get started quickly | README.md → QUICK_REFERENCE.md
Set up a new project | setup.sh or MIGRATION_CHECKLIST.md
Configure for your project | manifests/config/project.config
Learn all features | USAGE_GUIDE.md
Understand database scripts | manifests/scripts/db/*.sh
Work with git operations | manifests/scripts/git/*.sh
Set up Docker | manifests/docker/README.md
Configure environments | manifests/env/README.md
Set up CI/CD | manifests/ci/github-actions.yml or gitlab-ci.yml
See available commands | Makefile or run `make help`

## 💡 Pro Tips

1. **Start with the interactive setup**: Run `./setup.sh` for your first project
2. **Keep it simple**: Most of the time you only edit `project.config`
3. **Use the Makefile**: All common operations have shortcuts
4. **Read the scripts**: Each script is documented with comments
5. **Check the README files**: Each folder has its own README

---

**Need help?** Start with README.md and QUICK_REFERENCE.md!
