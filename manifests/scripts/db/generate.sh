#!/bin/bash
# generate.sh - Generate database schema/models

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config/project.config"

# Load environment variables if .env file exists
if [ -f ".env.tilt" ]; then
    source .env.tilt
fi

echo "🔨 Generating database schema/models..."

# Detect and run appropriate generation tool
if [ -f "services/api/prisma/schema.prisma" ]; then
    # Prisma generate
    echo "Using Prisma..."
    cd services/api
    npx prisma generate
    echo "✅ Prisma client generated"
    
    # Optionally generate ERD
    if command -v prisma-erd-generator &> /dev/null; then
        npx prisma-erd-generator
        echo "✅ ERD diagram generated"
    fi
    cd ../..
    
elif [ -f "services/api/go.mod" ] && grep -q "sqlc" "services/api/go.mod" 2>/dev/null; then
    # sqlc generate
    echo "Using sqlc..."
    cd services/api
    sqlc generate
    echo "✅ sqlc models generated"
    cd ../..
    
elif [ -f "services/api/sqlalchemy.py" ] || [ -f "services/api/models.py" ]; then
    # SQLAlchemy/Alembic autogenerate
    echo "Using Alembic autogenerate..."
    cd services/api
    alembic revision --autogenerate -m "Auto-generated migration"
    echo "✅ Migration generated"
    cd ../..
    
elif command -v diesel &> /dev/null && [ -f "services/api/diesel.toml" ]; then
    # Diesel (Rust)
    echo "Using Diesel..."
    cd services/api
    diesel print-schema > src/schema.rs
    echo "✅ Diesel schema generated"
    cd ../..
    
elif [ -f "services/api/ent/generate.go" ]; then
    # Ent (Go)
    echo "Using Ent..."
    cd services/api
    go generate ./ent
    echo "✅ Ent models generated"
    cd ../..
    
else
    echo "⚠️  No schema generation tool detected"
    echo ""
    echo "Supported tools:"
    echo "  - Prisma (prisma/schema.prisma)"
    echo "  - sqlc (Go)"
    echo "  - SQLAlchemy/Alembic (Python)"
    echo "  - Diesel (Rust)"
    echo "  - Ent (Go)"
    exit 1
fi

echo "✅ Generation completed successfully!"
