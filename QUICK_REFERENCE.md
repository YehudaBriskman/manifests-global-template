# 🚀 Quick Reference Card

## First Time Setup (3 steps)
```bash
./setup.sh      # Interactive configuration
make setup      # Clone repos & install
make up         # Start development
```

## Common Commands
```bash
make help           # Show all commands
make up             # Start Tilt
make down           # Stop Tilt
make restart        # Restart everything
```

## Database
```bash
make db-migrate     # Run migrations
make db-seed        # Seed data
make db-reset       # Nuclear reset
make db-backup      # Create backup
```

## Git Operations
```bash
make git-sync       # Pull latest for all
make git-status     # Check status of all
```

## Docker
```bash
make docker-db      # Start DB only
make docker-all     # Start all services
make docker-stop    # Stop all
```

## Moving to New Project
**Edit ONE file:** `manifests/config/project.config`

Or run: `./setup.sh`

## File Structure
```
manifests/
├── config/project.config    ⭐ Edit this
├── tilt/                    Tilt configs
├── docker/                  Docker Compose
├── scripts/db/              DB management (7 scripts)
├── scripts/git/             Git ops (4 scripts)
├── env/                     Env templates
└── ci/                      CI/CD configs
```

## Access Points
- Tilt UI: http://localhost:10350
- API: http://localhost:8080
- Frontend: http://localhost:3000
- Database: localhost:5432

## Environment Files
```bash
.env.tilt                   # Tilt settings
services/api/.env           # API config
services/frontend/.env      # Frontend config
services/worker/.env        # Worker config
```

## Troubleshooting Quick Fixes
```bash
# Port conflict
lsof -i :8080

# Database issue
make docker-db && make db-reset

# Tilt issue
make restart

# Clean everything
make clean
```

## Documentation
- `README.md` - Overview & quick start
- `USAGE_GUIDE.md` - Complete guide
- `MIGRATION_CHECKLIST.md` - New project setup
- `manifests/README.md` - Folder overview

## Key Philosophy
🎯 **Minimal Editing** - Change `project.config`, everything else adapts

## Support
```bash
make help                   # Available commands
./show-structure.sh         # View structure
cat manifests/config/project.config
```

---
📚 Full docs: [USAGE_GUIDE.md](USAGE_GUIDE.md)
