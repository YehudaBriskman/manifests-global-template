#!/bin/bash
# setup-all.sh - Setup all services (install dependencies, etc.)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config/project.config"

echo "⚙️  Setting up all service repositories..."
echo ""

# Parse services from config
IFS=' ' read -ra SERVICES_ARRAY <<< "${SERVICES//\"/}"

# Setup each service
for service in "${SERVICES_ARRAY[@]}"; do
    TARGET_DIR="services/${service}"
    
    if [ ! -d "$TARGET_DIR" ]; then
        echo "⚠️  ${service}: directory not found (skipping)"
        continue
    fi
    
    echo "⚙️  Setting up ${service}..."
    cd "$TARGET_DIR"
    
    # Detect and run appropriate setup
    if [ -f "package.json" ]; then
        echo "   📦 Installing npm dependencies..."
        npm install
        
    elif [ -f "go.mod" ]; then
        echo "   📦 Downloading Go modules..."
        go mod download
        
    elif [ -f "requirements.txt" ]; then
        echo "   📦 Installing Python dependencies..."
        if [ -d "venv" ]; then
            source venv/bin/activate
        else
            python -m venv venv
            source venv/bin/activate
        fi
        pip install -r requirements.txt
        
    elif [ -f "Cargo.toml" ]; then
        echo "   📦 Building Rust project..."
        cargo build
        
    elif [ -f "mix.exs" ]; then
        echo "   📦 Installing Elixir dependencies..."
        mix deps.get
        
    elif [ -f "Gemfile" ]; then
        echo "   📦 Installing Ruby gems..."
        bundle install
        
    else
        echo "   ⚠️  No package manager detected"
    fi
    
    # Copy environment file if example exists
    if [ -f ".env.example" ] && [ ! -f ".env" ]; then
        echo "   📋 Copying .env.example to .env"
        cp .env.example .env
        echo "   ⚠️  Don't forget to configure .env"
    fi
    
    # Copy service-specific env from manifests if it exists
    ENV_TEMPLATE="../../manifests/env/.env.${service}.example"
    if [ -f "$ENV_TEMPLATE" ] && [ ! -f ".env" ]; then
        echo "   📋 Copying environment template from manifests"
        cp "$ENV_TEMPLATE" .env
    fi
    
    echo "   ✅ ${service} setup complete"
    cd ../..
    echo ""
done

echo "✅ All services setup completed!"
echo ""
echo "Next steps:"
echo "  1. Review and update .env files in each service"
echo "  2. Run: tilt up"
