#!/bin/bash
# migrate.sh - Run database migrations

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config/project.config"

# Load environment variables if .env file exists
if [ -f ".env.tilt" ]; then
    source .env.tilt
fi

echo "🔄 Running database migrations..."

# Determine migration tool based on what's available
if [ -f "services/api/package.json" ] && grep -q "prisma" "services/api/package.json" 2>/dev/null; then
    # Prisma migrations
    echo "Using Prisma..."
    cd services/api
    npm run prisma:migrate:dev
    cd ../..
    
elif [ -f "services/api/go.mod" ] && grep -q "golang-migrate" "services/api/go.mod" 2>/dev/null; then
    # golang-migrate
    echo "Using golang-migrate..."
    migrate -path services/api/migrations \
            -database "postgres://${DB_USER}:${DB_PASSWORD}@${DB_HOST}:${DB_PORT}/${DB_NAME}?sslmode=disable" \
            up
            
elif [ -f "services/api/alembic.ini" ]; then
    # Alembic migrations (Python)
    echo "Using Alembic..."
    cd services/api
    alembic upgrade head
    cd ../..
    
elif [ -f "services/api/mix.exs" ]; then
    # Ecto migrations (Elixir)
    echo "Using Ecto..."
    cd services/api
    mix ecto.migrate
    cd ../..
    
elif [ -d "services/api/db/migrations" ]; then
    # Rails-style migrations
    echo "Using Rails migrations..."
    cd services/api
    bundle exec rails db:migrate
    cd ../..
    
else
    # Generic SQL migrations
    echo "Running SQL migrations..."
    if [ -d "services/api/migrations" ]; then
        for migration in services/api/migrations/*.sql; do
            if [ -f "$migration" ]; then
                echo "  Applying $(basename $migration)..."
                PGPASSWORD=${DB_PASSWORD} psql -h ${DB_HOST} -p ${DB_PORT} -U ${DB_USER} -d ${DB_NAME} -f "$migration"
            fi
        done
    else
        echo "⚠️  No migrations directory found"
        echo "   Expected: services/api/migrations/"
        exit 1
    fi
fi

echo "✅ Migrations completed successfully!"
