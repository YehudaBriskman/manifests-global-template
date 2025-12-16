# Docker Setup

This directory contains Docker Compose configurations for running services.

## Files

- `docker-compose.db.yml` - Database services only (PostgreSQL, Redis)
- `docker-compose.yml` - Full stack (all services + database)

## Quick Start

### Database Only (for development with Tilt)

```bash
docker-compose -f manifests/docker/docker-compose.db.yml up -d
```

### Full Stack

```bash
docker-compose -f manifests/docker/docker-compose.yml up -d
```

## Configuration

All Docker Compose files read from the project configuration and environment variables:

- Main config: `manifests/config/project.config`
- Environment: `.env.tilt`

### Customizing Ports

Edit `manifests/config/project.config`:

```bash
DB_PORT=5432
REDIS_PORT=6379
API_PORT=8080
FRONTEND_PORT=3000
```

### Using Different Database Images

```bash
DB_DOCKER_IMAGE=postgres:16-alpine  # or postgis/postgis:15-alpine
```

## Common Commands

```bash
# Start services
docker-compose -f manifests/docker/docker-compose.db.yml up -d

# Stop services
docker-compose -f manifests/docker/docker-compose.db.yml down

# View logs
docker-compose -f manifests/docker/docker-compose.db.yml logs -f

# View logs for specific service
docker-compose -f manifests/docker/docker-compose.db.yml logs -f postgres

# Restart a service
docker-compose -f manifests/docker/docker-compose.db.yml restart postgres

# Remove volumes (WARNING: deletes data)
docker-compose -f manifests/docker/docker-compose.db.yml down -v
```

## Accessing Services

- PostgreSQL: `localhost:5432`
- Redis: `localhost:6379`
- API: `localhost:8080`
- Frontend: `localhost:3000`

## Database Connection

```bash
# Using psql
psql -h localhost -p 5432 -U postgres -d myproject_db

# Using connection string
postgresql://postgres:postgres@localhost:5432/myproject_db
```

## Healthchecks

All services include healthchecks. Check status:

```bash
docker-compose -f manifests/docker/docker-compose.db.yml ps
```

## Troubleshooting

### Port Already in Use

```bash
# Find what's using the port
lsof -i :5432

# Or change the port in project.config
DB_PORT=5433
```

### Database Won't Start

```bash
# Check logs
docker-compose -f manifests/docker/docker-compose.db.yml logs postgres

# Remove old data and restart
docker-compose -f manifests/docker/docker-compose.db.yml down -v
docker-compose -f manifests/docker/docker-compose.db.yml up -d
```

### Permission Issues

```bash
# Ensure proper permissions on volumes
docker-compose -f manifests/docker/docker-compose.db.yml down
sudo chown -R $(id -u):$(id -g) ./data
docker-compose -f manifests/docker/docker-compose.db.yml up -d
```
