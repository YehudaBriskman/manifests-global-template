#!/usr/bin/env pwsh
# show-structure.ps1 - Display the project structure
# Requires: PowerShell 7+

Write-Host ""
Write-Host "Project Structure" -ForegroundColor Cyan
Write-Host "================================================================" -ForegroundColor DarkGray
Write-Host ""

# Try to use tree command if available (Windows 10+)
$treeCmd = Get-Command tree.com -ErrorAction SilentlyContinue

if ($treeCmd) {
    try {
        # Windows tree command - exclude common directories
        $excludeDirs = @('node_modules', 'dist', 'build', 'coverage', '.git', 'vendor', 'target', '__pycache__')
        Write-Host "Note: Tree view may include some excluded directories (node_modules, dist, etc.)" -ForegroundColor DarkGray
        Write-Host ""
        & tree.com /F /A
        Write-Host ""
    }
    catch {
        $treeCmd = $null
    }
}

if (-not $treeCmd) {
    # Fallback: Manual ASCII tree structure
    Write-Host "Project Root/" -ForegroundColor Yellow
    Write-Host "+-- manifests/                    " -NoNewline; Write-Host "# Portable configuration folder" -ForegroundColor Green
    Write-Host "|   +-- config/" -ForegroundColor Yellow
    Write-Host "|   |   +-- project.config       " -NoNewline; Write-Host "# Main configuration (EDIT THIS)" -ForegroundColor Cyan
    Write-Host "|   +-- tilt/" -ForegroundColor Yellow
    Write-Host "|   |   +-- extensions.tilt      " -NoNewline; Write-Host "# Tilt helpers" -ForegroundColor DarkGray
    Write-Host "|   |   +-- tilt_dependencies.sh " -NoNewline; Write-Host "# Install Tilt extensions (bash)" -ForegroundColor DarkGray
    Write-Host "|   |   +-- tilt_dependencies.ps1" -NoNewline; Write-Host "# Install Tilt extensions (PowerShell)" -ForegroundColor DarkGray
    Write-Host "|   +-- docker/" -ForegroundColor Yellow
    Write-Host "|   |   +-- docker-compose.db.yml    " -NoNewline; Write-Host "# Database only" -ForegroundColor DarkGray
    Write-Host "|   |   +-- docker-compose.yml       " -NoNewline; Write-Host "# Full stack" -ForegroundColor DarkGray
    Write-Host "|   +-- scripts/" -ForegroundColor Yellow
    Write-Host "|   |   +-- db/                  " -NoNewline; Write-Host "# Database management" -ForegroundColor Green
    Write-Host "|   |   |   +-- migrate.sh" -ForegroundColor DarkGray
    Write-Host "|   |   |   +-- seed.sh" -ForegroundColor DarkGray
    Write-Host "|   |   |   +-- reset.sh" -ForegroundColor DarkGray
    Write-Host "|   |   |   +-- wipe.sh" -ForegroundColor DarkGray
    Write-Host "|   |   |   +-- generate.sh" -ForegroundColor DarkGray
    Write-Host "|   |   |   +-- download.sh" -ForegroundColor DarkGray
    Write-Host "|   |   |   +-- restore.sh" -ForegroundColor DarkGray
    Write-Host "|   |   +-- git/                 " -NoNewline; Write-Host "# Git operations" -ForegroundColor Green
    Write-Host "|   |       +-- clone-all.sh" -ForegroundColor DarkGray
    Write-Host "|   |       +-- sync-all.sh" -ForegroundColor DarkGray
    Write-Host "|   |       +-- setup-all.sh" -ForegroundColor DarkGray
    Write-Host "|   |       +-- status-all.sh" -ForegroundColor DarkGray
    Write-Host "|   +-- env/                     " -NoNewline; Write-Host "# Environment templates" -ForegroundColor Green
    Write-Host "|   |   +-- .env.tilt.example" -ForegroundColor DarkGray
    Write-Host "|   |   +-- .env.api.example" -ForegroundColor DarkGray
    Write-Host "|   |   +-- .env.frontend.example" -ForegroundColor DarkGray
    Write-Host "|   |   +-- .env.worker.example" -ForegroundColor DarkGray
    Write-Host "|   +-- ci/                      " -NoNewline; Write-Host "# CI/CD configs" -ForegroundColor Green
    Write-Host "|       +-- github-actions.yml" -ForegroundColor DarkGray
    Write-Host "|       +-- gitlab-ci.yml" -ForegroundColor DarkGray
    Write-Host "+-- services/                    " -NoNewline; Write-Host "# Your microservices" -ForegroundColor Green
    Write-Host "|   +-- api/" -ForegroundColor Yellow
    Write-Host "|   +-- worker/" -ForegroundColor Yellow
    Write-Host "|   +-- frontend/" -ForegroundColor Yellow
    Write-Host "+-- Tiltfile                     " -NoNewline; Write-Host "# Tilt entry point" -ForegroundColor Cyan
    Write-Host "+-- Makefile                     " -NoNewline; Write-Host "# Common commands" -ForegroundColor Cyan
    Write-Host "+-- setup.sh                     " -NoNewline; Write-Host "# Interactive setup" -ForegroundColor Cyan
    Write-Host "+-- .env.tilt                    " -NoNewline; Write-Host "# Environment config (not committed)" -ForegroundColor DarkYellow
    Write-Host "+-- USAGE_GUIDE.md              " -NoNewline; Write-Host "# Complete documentation" -ForegroundColor Cyan
    Write-Host ""
}

Write-Host "================================================================" -ForegroundColor DarkGray
Write-Host "Quick Commands:" -ForegroundColor Yellow
Write-Host "   ./setup.sh        - Interactive project configuration" -ForegroundColor White
Write-Host "   make help         - Show all available commands" -ForegroundColor White
Write-Host "   make setup        - Clone repos and install dependencies" -ForegroundColor White
Write-Host "   make up           - Start development environment" -ForegroundColor White
Write-Host "   make db-reset     - Reset database" -ForegroundColor White
Write-Host ""
