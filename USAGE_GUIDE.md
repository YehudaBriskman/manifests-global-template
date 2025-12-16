# Manifests Folder - Complete Usage Guide

This guide will help you use and customize the manifests folder for your projects.

## 📋 Table of Contents

1. [Quick Start](#quick-start)
2. [Moving to a New Project](#moving-to-a-new-project)
3. [Architecture](#architecture)
4. [Daily Workflow](#daily-workflow)
5. [Customization Guide](#customization-guide)
6. [Troubleshooting](#troubleshooting)

## 🚀 Quick Start

### First Time Setup

1. **Run the setup script:**
   ```bash
   ./setup.sh
   ```
   This interactive script will configure your project.

2. **Clone all repositories:**
   ```bash
   make setup
   ```

3. **Start development:**
   ```bash
   make up
   ```

That's it! Your entire development environment is now running.

## 📦 Moving to a New Project

When you want to use this manifests folder in a new project, you only need to edit **ONE file**:

### The Magic File: `manifests/config/project.config`

```bash
# Edit these values for your new project:
PROJECT_NAME=new-project-name
PROJECT_NAMESPACE=your-company
SERVICES="api worker frontend admin"  # Your services
GIT_ORG=github.com/your-company
DB_NAME=new_project_db
# ... etc
```

**That's it!** Everything else reads from this file.

Alternatively, run `./setup.sh` for an interactive configuration.

### What Changes Automatically

When you update `project.config`, these automatically adapt:
- ✅ Database connection strings
- ✅ Docker container names
- ✅ Git repository URLs
- ✅ Service ports
- ✅ Tilt configuration
- ✅ All scripts

## 🏗️ Architecture

```
manifests/
├── config/
│   └── project.config          # ⭐ The ONE file to edit
├── tilt/
│   ├── extensions.tilt         # Tilt helper functions
│   └── tilt_dependencies.sh    # Install Tilt extensions
├── docker/
│   ├── docker-compose.db.yml   # Database only
│   └── docker-compose.yml      # Full stack
├── scripts/
│   ├── db/
│   │   ├── migrate.sh         # Run migrations
│   │   ├── seed.sh            # Seed data
│   │   ├── reset.sh           # Reset database
│   │   ├── wipe.sh            # Wipe tables
│   │   ├── generate.sh        # Generate schema
│   │   ├── download.sh        # Backup database
│   │   └── restore.sh         # Restore backup
│   └── git/
│       ├── clone-all.sh       # Clone all repos
│       ├── sync-all.sh        # Pull latest changes
│       ├── setup-all.sh       # Install dependencies
│       └── status-all.sh      # Check git status
├── env/
│   ├── .env.tilt.example      # Tilt environment
│   ├── .env.api.example       # API service
│   ├── .env.frontend.example  # Frontend service
│   └── .env.worker.example    # Worker service
└── ci/
    ├── github-actions.yml     # GitHub Actions workflow
    └── gitlab-ci.yml          # GitLab CI configuration
```

## 📅 Daily Workflow

### Starting Your Day

```bash
# Pull latest changes for all services
make git-sync

# Start development environment
make up
```

### Working with Database

```bash
# Run migrations
make db-migrate

# Seed database
make db-seed

# Reset everything (drop, create, migrate, seed)
make db-reset

# Create a backup
make db-backup

# Generate schema/models
make db-generate
```

### Working with Docker

```bash
# Start database only
make docker-db

# Start full stack
make docker-all

# View logs
make docker-logs

# Stop everything
make docker-stop
```

### Git Operations

```bash
# Check status of all services
make git-status

# Sync all services
make git-sync

# Initial clone of all repos
make setup
```

### Running Tests

```bash
# Lint all services
make lint

# Test all services
make test
```

## 🎨 Customization Guide

### Adding a New Service

1. **Add to `project.config`:**
   ```bash
   SERVICES="api worker frontend new-service"
   ```

2. **Create environment template** (optional):
   ```bash
   cp manifests/env/.env.api.example manifests/env/.env.new-service.example
   ```

3. **Update Docker Compose** (if needed):
   Edit `manifests/docker/docker-compose.yml` to add your service.

4. **Clone and setup:**
   ```bash
   make git-sync
   make install
   ```

### Changing Database

#### PostgreSQL → MySQL

1. Update `project.config`:
   ```bash
   DB_DOCKER_IMAGE=mysql:8
   ```

2. Update `docker-compose.db.yml`:
   ```yaml
   mysql:
     image: ${DB_DOCKER_IMAGE}
     environment:
       MYSQL_DATABASE: ${DB_NAME}
       MYSQL_USER: ${DB_USER}
       MYSQL_PASSWORD: ${DB_PASSWORD}
       MYSQL_ROOT_PASSWORD: ${DB_PASSWORD}
   ```

#### Adding MongoDB

1. Add to `docker-compose.db.yml`:
   ```yaml
   mongodb:
     image: mongo:7
     ports:
       - "27017:27017"
     environment:
       MONGO_INITDB_DATABASE: ${DB_NAME}
   ```

### Customizing Tilt

Edit `Tiltfile` in your project root to:
- Add custom resources
- Configure hot reload
- Add custom buttons
- Set up port forwards

Example - adding a custom button:
```python
local_resource(
    'run-tests',
    cmd='npm test',
    trigger_mode=TRIGGER_MODE_MANUAL,
    auto_init=False,
    labels=['testing']
)
```

### Customizing Scripts

All scripts read from `project.config`, but you can customize them:

1. **Copy the script:**
   ```bash
   cp manifests/scripts/db/migrate.sh manifests/scripts/db/migrate-custom.sh
   ```

2. **Modify it** for your needs

3. **Call it from Makefile:**
   ```makefile
   .PHONY: db-migrate-custom
   db-migrate-custom:
       ./manifests/scripts/db/migrate-custom.sh
   ```

## 🔧 Troubleshooting

### Tilt Issues

**Problem: Tilt not finding services**
```bash
# Check your Tiltfile
tilt doctor

# Verify services directory exists
ls -la services/
```

**Problem: Port conflicts**
```bash
# Check what's using the port
lsof -i :8080

# Change port in project.config
API_PORT=8081
```

### Database Issues

**Problem: Can't connect to database**
```bash
# Check if database is running
make docker-db
docker ps | grep postgres

# Verify connection
psql -h localhost -p 5432 -U postgres -d myproject_db
```

**Problem: Migrations fail**
```bash
# Wipe and reset
make db-wipe
make db-migrate
```

### Git Issues

**Problem: Clone fails**
```bash
# Check Git URL in project.config
cat manifests/config/project.config | grep GIT

# Verify repository exists
curl -I https://github.com/your-org/your-repo
```

**Problem: Sync shows uncommitted changes**
```bash
# Check status of all repos
make git-status

# Commit or stash changes before syncing
```

### Environment Variables

**Problem: Variables not loading**
```bash
# Verify .env.tilt exists
ls -la .env.tilt

# Check for syntax errors (no spaces around =)
cat .env.tilt

# Reload Tilt
make restart
```

## 🎯 Best Practices

### 1. Version Control

✅ **Do commit:**
- `manifests/` folder
- `.env.*.example` files
- `project.config`
- All scripts

❌ **Don't commit:**
- `.env` files
- `.env.tilt` file
- `manifests/scripts/db/backups/`
- Sensitive API keys

### 2. Secret Management

For production:
```bash
# Use a secrets manager
aws secretsmanager get-secret-value --secret-id prod/db-password

# Or environment-specific files (not committed)
.env.production
```

### 3. Team Onboarding

New team member setup:
```bash
git clone <your-repo>
cd <your-repo>
./setup.sh  # Interactive setup
make setup  # Clone all services
make up     # Start development
```

### 4. Keeping Manifests Updated

When you make improvements to scripts or configs:
```bash
# Commit to your shared manifests repository
cd manifests/
git add .
git commit -m "feat: improve database reset script"
git push
```

Then in other projects:
```bash
cd manifests/
git pull
```

## 📚 Additional Resources

- [Tilt Documentation](https://docs.tilt.dev/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [GitLab CI Documentation](https://docs.gitlab.com/ee/ci/)

## 🤝 Contributing

To improve this manifests folder:

1. Make your changes
2. Test in a sample project
3. Document the changes
4. Commit and share with the team

## 📞 Getting Help

If you encounter issues:

1. Check this guide's troubleshooting section
2. Run `make help` to see all available commands
3. Check individual README files in each folder
4. Ask your team for help

---

**Remember:** The goal is **minimal editing** when moving between projects. If you find yourself editing many files, consider consolidating that configuration into `project.config`.
