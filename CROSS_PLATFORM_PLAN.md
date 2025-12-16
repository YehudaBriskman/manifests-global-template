# Cross-Platform Implementation Plan

## Overview
Convert the manifests-portable-complete project to work natively on both Windows and Linux without requiring WSL.

## Current State
- 15 bash scripts (.sh files)
- Unix-style Makefile
- Works on: Linux, macOS, Windows (WSL only)
- Target: Linux, macOS, Windows (native)

## Implementation Strategy: Dual Scripts with Auto-Detection

### Phase 1: PowerShell Scripts (Windows Native)
Create PowerShell equivalents for all bash scripts while keeping the originals.

#### 1.1 Root Scripts
- [x] `setup.ps1` - Interactive setup (COMPLETED)
- [ ] `show-structure.ps1` - Display project structure

#### 1.2 Database Scripts (manifests/scripts/db/)
All 7 scripts need PowerShell versions:
- [ ] `migrate.ps1` - Run database migrations (auto-detects: Prisma, golang-migrate, Alembic, Ecto, Rails, SQL files)
- [ ] `seed.ps1` - Seed database (auto-detects: Prisma, Go, Python, Elixir, Rails, SQL files)
- [ ] `reset.ps1` - Drop, create, migrate, seed (calls migrate.ps1 and seed.ps1)
- [ ] `wipe.ps1` - Drop all tables without recreating database
- [ ] `generate.ps1` - Generate schema/models (auto-detects: Prisma, sqlc, Alembic, Diesel, Ent)
- [ ] `download.ps1` - Backup database to compressed file
- [ ] `restore.ps1` - Restore database from backup

#### 1.3 Git Scripts (manifests/scripts/git/)
All 4 scripts need PowerShell versions:
- [ ] `clone-all.ps1` - Clone all service repositories
- [ ] `setup-all.ps1` - Install dependencies for all services (auto-detects: npm, Go, Python, Rust, Elixir, Ruby)
- [ ] `sync-all.ps1` - Pull latest changes for all services
- [ ] `status-all.ps1` - Check git status across all services

#### 1.4 Tilt Scripts (manifests/tilt/)
- [ ] `tilt_dependencies.ps1` - Install Tilt extensions

### Phase 2: Cross-Platform Launcher
Create a unified entry point that detects OS and calls the appropriate script.

#### 2.1 Smart Launcher Options
**Option A: Bash wrapper that calls PowerShell on Windows**
```bash
#!/bin/bash
# Works on Linux/Mac, detects Windows and calls .ps1
if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
    powershell.exe -File "./script.ps1" "$@"
else
    ./script.sh "$@"
fi
```

**Option B: Dual extension with symbolic links**
- Keep both .sh and .ps1 files
- User calls the appropriate one based on their OS
- Simplest approach, no magic

**Option C: Node.js launcher (requires Node)**
- Single JavaScript file that works everywhere
- Detects OS and calls appropriate script
- Good if project already uses Node

**Recommended: Option B** (simplest, most transparent)

### Phase 3: Task Runner (Makefile Alternative)

#### 3.1 PowerShell Task Runner
Create `make.ps1` that mirrors all Makefile targets:

```powershell
# Usage: .\make.ps1 <command>
# Example: .\make.ps1 up
```

Commands to implement:
- `help` - Show all available commands
- `setup` - Initial setup (clone repos, install deps)
- `up` / `down` / `restart` - Tilt commands
- `db-migrate` / `db-seed` / `db-reset` / `db-wipe` / `db-generate` / `db-backup` / `db-restore` - Database commands
- `docker-db` / `docker-all` / `docker-stop` / `docker-logs` - Docker commands
- `git-sync` / `git-status` - Git commands
- `install` / `clean` - Development commands
- `lint` / `test` - Testing commands
- `ci-setup-github` / `ci-setup-gitlab` - CI/CD setup

#### 3.2 Update Existing Makefile
Modify Makefile to detect Windows and delegate to make.ps1:
```makefile
ifeq ($(OS),Windows_NT)
    # On Windows, delegate to PowerShell
    %:
        @powershell.exe -File make.ps1 $@
else
    # Existing Unix commands
    ...
endif
```

### Phase 4: Documentation Updates

#### 4.1 README.md Updates
- Add Windows-specific quick start section
- Update command examples to show both syntaxes:
  - Linux/Mac: `make setup` or `./setup.sh`
  - Windows: `.\make.ps1 setup` or `.\setup.ps1`
- Add Windows prerequisites (PowerShell 5.1+, Docker Desktop, Git)

#### 4.2 New Documentation
- Create `WINDOWS.md` - Windows-specific setup guide
- Update `USAGE_GUIDE.md` with Windows examples
- Add troubleshooting section for Windows-specific issues

### Phase 5: Path Compatibility

#### 5.1 Config File Updates
Ensure `project.config` uses forward slashes (works on both):
```bash
# Good (works everywhere)
PATH=services/api

# Bad (Windows only)
PATH=services\api
```

#### 5.2 Environment Variables
PowerShell scripts should handle both Unix and Windows environment loading:
```powershell
# Load from .env.tilt
if (Test-Path ".env.tilt") {
    Get-Content ".env.tilt" | ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') {
            [Environment]::SetEnvironmentVariable($matches[1], $matches[2])
        }
    }
}
```

### Phase 6: Testing Strategy

#### 6.1 Test Matrix
Test on:
- Windows 10/11 (PowerShell 5.1 and 7+)
- Ubuntu 20.04/22.04
- macOS (Intel and Apple Silicon)

#### 6.2 Test Scenarios
For each OS:
1. Run `./setup.sh` (or `.\setup.ps1` on Windows)
2. Verify `project.config` is created correctly
3. Test database scripts (requires PostgreSQL)
4. Test git scripts (requires test repositories)
5. Test make commands (or `make.ps1` on Windows)

## Key Considerations

### PowerShell Compatibility
- Target PowerShell 5.1+ (comes with Windows 10/11)
- All scripts should work with both PowerShell 5.1 and PowerShell Core 7+
- Use compatible cmdlets (avoid 6.0+ only features)

### Path Handling
- Always use forward slashes in configs
- PowerShell scripts should use `Join-Path` for path construction
- Test with spaces in paths

### Database Tools
- `psql`, `pg_dump` must be in PATH on Windows
- Recommend PostgreSQL Windows installer
- Alternative: Docker-based database tools

### Git on Windows
- Git Bash vs CMD vs PowerShell considerations
- Ensure scripts work in PowerShell (not Git Bash)

### Docker on Windows
- Docker Desktop must be running
- WSL2 backend recommended but not required
- Handle Windows-style volume mounts if needed

## File Structure After Implementation

```
manifests-portable-complete/
├── setup.sh                          # Linux/Mac setup
├── setup.ps1                         # Windows setup (NEW)
├── show-structure.sh                 # Linux/Mac
├── show-structure.ps1                # Windows (NEW)
├── Makefile                          # Linux/Mac task runner (UPDATED)
├── make.ps1                          # Windows task runner (NEW)
├── CROSS_PLATFORM_PLAN.md           # This file (NEW)
├── WINDOWS.md                        # Windows guide (NEW)
├── README.md                         # (UPDATED)
├── USAGE_GUIDE.md                   # (UPDATED)
└── manifests/
    ├── scripts/
    │   ├── db/
    │   │   ├── migrate.sh
    │   │   ├── migrate.ps1           # (NEW)
    │   │   ├── seed.sh
    │   │   ├── seed.ps1              # (NEW)
    │   │   ├── reset.sh
    │   │   ├── reset.ps1             # (NEW)
    │   │   ├── wipe.sh
    │   │   ├── wipe.ps1              # (NEW)
    │   │   ├── generate.sh
    │   │   ├── generate.ps1          # (NEW)
    │   │   ├── download.sh
    │   │   ├── download.ps1          # (NEW)
    │   │   ├── restore.sh
    │   │   └── restore.ps1           # (NEW)
    │   └── git/
    │       ├── clone-all.sh
    │       ├── clone-all.ps1         # (NEW)
    │       ├── setup-all.sh
    │       ├── setup-all.ps1         # (NEW)
    │       ├── sync-all.sh
    │       ├── sync-all.ps1          # (NEW)
    │       ├── status-all.sh
    │       └── status-all.ps1        # (NEW)
    └── tilt/
        ├── tilt_dependencies.sh
        └── tilt_dependencies.ps1     # (NEW)
```

## Implementation Order

1. **Root scripts** (setup.ps1) ✅ DONE
2. **PowerShell task runner** (make.ps1) - Most important for developer experience
3. **Git scripts** (.ps1 versions) - Needed for initial setup
4. **Database scripts** (.ps1 versions) - Core functionality
5. **Tilt scripts** (.ps1 versions) - Development workflow
6. **Makefile updates** - Cross-platform delegation
7. **Documentation** - README, WINDOWS.md, USAGE_GUIDE updates

## Timeline Estimate

- Total files to create: ~15 PowerShell scripts + 1 task runner + docs
- Each script: 30-60 minutes (with testing)
- Total: 4-6 hours of implementation work

## Next Steps

1. Review and approve this plan
2. Decide on launcher strategy (Option A, B, or C)
3. Begin implementation in the order specified above
4. Test each component as it's created
5. Update documentation continuously

## Questions for Review

1. Do you want to keep both .sh and .ps1 files visible, or create a launcher?
2. Should we support PowerShell 5.1 (Windows default) or require PowerShell 7+?
3. Are there any specific Windows environments we should test (Git Bash compatibility)?
4. Do you want CI/CD integration to test both Windows and Linux scripts?
