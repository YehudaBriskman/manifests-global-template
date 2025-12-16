#!/bin/bash
# reset.sh - Reset database (drop, create, migrate, seed)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config/project.config"

# Load environment variables if .env file exists
if [ -f ".env.tilt" ]; then
    source .env.tilt
fi

echo "⚠️  WARNING: This will DELETE ALL DATA in the database!"
echo "   Database: ${DB_NAME}"
echo "   Host: ${DB_HOST}:${DB_PORT}"
echo ""

# Skip confirmation if --force flag is provided
if [ "$1" != "--force" ]; then
    read -p "Are you sure you want to continue? (yes/no): " -r
    echo
    if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
        echo "❌ Reset cancelled"
        exit 1
    fi
fi

echo "🗑️  Dropping database..."
PGPASSWORD=${DB_PASSWORD} psql -h ${DB_HOST} -p ${DB_PORT} -U ${DB_USER} -d postgres -c "DROP DATABASE IF EXISTS ${DB_NAME};"

echo "📦 Creating database..."
PGPASSWORD=${DB_PASSWORD} psql -h ${DB_HOST} -p ${DB_PORT} -U ${DB_USER} -d postgres -c "CREATE DATABASE ${DB_NAME};"

echo "🔄 Running migrations..."
"$SCRIPT_DIR/migrate.sh"

echo "🌱 Seeding database..."
"$SCRIPT_DIR/seed.sh"

echo ""
echo "✅ Database reset completed successfully!"
