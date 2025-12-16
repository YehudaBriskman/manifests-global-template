# Manifests Folder - Portable Development Environment

This folder contains all the configuration and scripts needed to set up and run your project across different environments with minimal editing.

## 📁 Folder Structure

```
manifests/
├── tilt/                   # Tilt configuration files
├── docker/                 # Docker compose files
├── scripts/
│   ├── db/                # Database management scripts
│   └── git/               # Git/repo management scripts
├── env/                   # Environment variable templates
├── ci/                    # CI/CD configurations
└── config/                # Project-specific config template
```

## 🚀 Quick Start

1. Copy this manifests folder to your new project
2. Edit `config/project.config` with your project details
3. Copy env templates: `cp env/.env.tilt.example .env.tilt`
4. Run: `tilt up`

## 🔧 Configuration

Most project-specific values are centralized in `config/project.config`. Edit this file when moving to a new project.

## 📚 Documentation

- [Tilt Setup](./tilt/README.md)
- [Docker Setup](./docker/README.md)
- [Database Scripts](./scripts/db/README.md)
- [Git Scripts](./scripts/git/README.md)
- [Environment Variables](./env/README.md)
- [CI/CD Setup](./ci/README.md)
