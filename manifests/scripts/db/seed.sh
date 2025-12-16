#!/bin/bash
# seed.sh - Seed database with initial data

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config/project.config"

# Load environment variables if .env file exists
if [ -f ".env.tilt" ]; then
    source .env.tilt
fi

echo "🌱 Seeding database..."

# Check for seed files in different formats
if [ -f "services/api/prisma/seed.ts" ] || [ -f "services/api/prisma/seed.js" ]; then
    # Prisma seed
    echo "Using Prisma seed..."
    cd services/api
    npm run prisma:seed || npx prisma db seed
    cd ../..
    
elif [ -f "services/api/seeds/seed.go" ]; then
    # Go seed
    echo "Using Go seed..."
    cd services/api
    go run seeds/seed.go
    cd ../..
    
elif [ -f "services/api/seeds.py" ]; then
    # Python seed
    echo "Using Python seed..."
    cd services/api
    python seeds.py
    cd ../..
    
elif [ -f "services/api/priv/repo/seeds.exs" ]; then
    # Elixir seed
    echo "Using Elixir seed..."
    cd services/api
    mix run priv/repo/seeds.exs
    cd ../..
    
elif [ -f "services/api/db/seeds.rb" ]; then
    # Rails seed
    echo "Using Rails seed..."
    cd services/api
    bundle exec rails db:seed
    cd ../..
    
elif [ -d "services/api/seeds" ]; then
    # SQL seed files
    echo "Running SQL seed files..."
    for seed_file in services/api/seeds/*.sql; do
        if [ -f "$seed_file" ]; then
            echo "  Loading $(basename $seed_file)..."
            PGPASSWORD=${DB_PASSWORD} psql -h ${DB_HOST} -p ${DB_PORT} -U ${DB_USER} -d ${DB_NAME} -f "$seed_file"
        fi
    done
    
else
    echo "⚠️  No seed files found"
    echo "   Create one of:"
    echo "   - services/api/prisma/seed.ts"
    echo "   - services/api/seeds/seed.go"
    echo "   - services/api/seeds.py"
    echo "   - services/api/seeds/*.sql"
    exit 1
fi

echo "✅ Database seeded successfully!"
