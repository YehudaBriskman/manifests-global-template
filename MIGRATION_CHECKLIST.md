# 📋 New Project Migration Checklist

Use this checklist when copying the manifests folder to a new project.

## ✅ Pre-Migration

- [ ] Copy entire `manifests/` folder to new project
- [ ] Copy `Tiltfile` to project root
- [ ] Copy `Makefile` to project root
- [ ] Copy `setup.sh` to project root
- [ ] Copy `show-structure.sh` to project root
- [ ] Copy `README.md` to project root
- [ ] Copy `USAGE_GUIDE.md` to project root

## ✅ Configuration (Choose One)

### Option A: Interactive Setup (Recommended)
- [ ] Run `./setup.sh`
- [ ] Follow the prompts
- [ ] Review generated `.env.tilt`

### Option B: Manual Configuration
- [ ] Edit `manifests/config/project.config`
  - [ ] Update `PROJECT_NAME`
  - [ ] Update `PROJECT_NAMESPACE`
  - [ ] Update `SERVICES` list
  - [ ] Update `GIT_ORG` and `GIT_BASE_URL`
  - [ ] Update database settings
  - [ ] Update port numbers
  - [ ] Update Docker registry
- [ ] Copy environment file: `cp manifests/env/.env.tilt.example .env.tilt`
- [ ] Edit `.env.tilt` with your values

## ✅ Repository Setup

- [ ] Run `make setup` to clone all repositories
- [ ] Or manually clone: `./manifests/scripts/git/clone-all.sh`
- [ ] Verify all services cloned: `ls services/`

## ✅ Dependencies

- [ ] Install Tilt extensions: `./manifests/tilt/tilt_dependencies.sh`
- [ ] Install service dependencies: `./manifests/scripts/git/setup-all.sh`
- [ ] Or use: `make install`

## ✅ Environment Files

For each service, copy environment template:
- [ ] API: `cp manifests/env/.env.api.example services/api/.env`
- [ ] Frontend: `cp manifests/env/.env.frontend.example services/frontend/.env`
- [ ] Worker: `cp manifests/env/.env.worker.example services/worker/.env`
- [ ] Review and update each `.env` file with actual values

## ✅ Database Setup

- [ ] Start database: `make docker-db`
- [ ] Verify database is running: `docker ps | grep postgres`
- [ ] Run migrations: `make db-migrate`
- [ ] Seed database: `make db-seed`

## ✅ Verification

- [ ] Start Tilt: `make up`
- [ ] Check Tilt UI: http://localhost:10350
- [ ] Verify all services are green
- [ ] Test API: `curl http://localhost:8080/health`
- [ ] Test Frontend: Open http://localhost:3000
- [ ] Check logs for errors

## ✅ Git Setup

- [ ] Add `.gitignore` (or verify it exists)
- [ ] Make sure `.env*` files are ignored
- [ ] Make sure `manifests/scripts/db/backups/` is ignored
- [ ] Commit manifests folder: `git add manifests/`
- [ ] Commit support files: `git add Makefile Tiltfile setup.sh`

## ✅ CI/CD Setup (Optional)

### For GitHub
- [ ] Copy workflow: `make ci-setup-github`
- [ ] Add secrets in GitHub:
  - [ ] `DOCKER_USERNAME`
  - [ ] `DOCKER_PASSWORD`
  - [ ] Other service API keys
- [ ] Push and verify workflow runs

### For GitLab
- [ ] Copy config: `make ci-setup-gitlab`
- [ ] Add variables in GitLab:
  - [ ] `CI_REGISTRY_USER`
  - [ ] `CI_REGISTRY_PASSWORD`
  - [ ] Other service API keys
- [ ] Push and verify pipeline runs

## ✅ Documentation

- [ ] Update project README with setup instructions
- [ ] Document any custom scripts you added
- [ ] Document project-specific environment variables
- [ ] Add team onboarding guide

## ✅ Team Rollout

- [ ] Share setup instructions with team
- [ ] Do a live demo of the setup process
- [ ] Document any issues encountered
- [ ] Update this checklist with improvements

## 🎉 Post-Migration

- [ ] Test full development workflow
- [ ] Verify database operations work
- [ ] Verify git operations work
- [ ] Test CI/CD pipeline
- [ ] Celebrate! 🎊

## 📝 Common Gotchas

### Port Conflicts
If ports are already in use:
```bash
# Find what's using the port
lsof -i :8080

# Update port in project.config
API_PORT=8081
```

### Database Connection
If can't connect to database:
```bash
# Make sure it's running
make docker-db
docker ps

# Check connection string in .env files
```

### Missing Dependencies
If services won't start:
```bash
# Reinstall dependencies
make install

# Or per service
cd services/api && npm install
```

### Git Clone Failures
If repos won't clone:
```bash
# Check Git URL format in project.config
cat manifests/config/project.config | grep GIT

# Verify you have access to repos
git ls-remote https://github.com/org/repo
```

## 🆘 Emergency Commands

```bash
# Nuclear reset - start fresh
make docker-stop
make clean
rm -rf services/*
make setup

# Database issues
make db-reset --force

# Tilt issues
make down
rm -rf ~/.tilt-dev/
make up
```

## ✅ Success Criteria

Your migration is successful when:

- [ ] `make up` starts all services
- [ ] All services show green in Tilt UI
- [ ] API responds to health checks
- [ ] Frontend loads in browser
- [ ] Database operations work
- [ ] Git operations work
- [ ] Team members can run `./setup.sh && make up` successfully

---

**Time Estimate:** 10-15 minutes for experienced users, 30-45 minutes first time

**Pro Tip:** Do a test migration in a sample project before rolling out to your main project!
