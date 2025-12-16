#!/bin/bash
# sync-all.sh - Pull latest changes for all services

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config/project.config"

echo "🔄 Syncing all service repositories..."
echo ""

# Parse services from config
IFS=' ' read -ra SERVICES_ARRAY <<< "${SERVICES//\"/}"

# Track if any service had changes
CHANGES_DETECTED=false

# Sync each service
for service in "${SERVICES_ARRAY[@]}"; do
    TARGET_DIR="services/${service}"
    
    if [ ! -d "$TARGET_DIR" ]; then
        echo "⚠️  ${service}: directory not found (run clone-all.sh first)"
        continue
    fi
    
    echo "🔄 ${service}:"
    cd "$TARGET_DIR"
    
    # Check for uncommitted changes
    if ! git diff-index --quiet HEAD -- 2>/dev/null; then
        echo "   ⚠️  Warning: Uncommitted changes detected"
        git status --short
        echo ""
        cd ../..
        continue
    fi
    
    # Fetch latest
    CURRENT_BRANCH=$(git branch --show-current)
    echo "   Branch: ${CURRENT_BRANCH}"
    
    # Fetch and check for updates
    git fetch origin
    LOCAL=$(git rev-parse HEAD)
    REMOTE=$(git rev-parse origin/${CURRENT_BRANCH})
    
    if [ "$LOCAL" = "$REMOTE" ]; then
        echo "   ✅ Already up to date"
    else
        echo "   📥 Pulling changes..."
        git pull origin "${CURRENT_BRANCH}"
        echo "   ✅ Updated"
        CHANGES_DETECTED=true
    fi
    
    cd ../..
    echo ""
done

if [ "$CHANGES_DETECTED" = true ]; then
    echo "🎉 Some services were updated!"
    echo "   Consider restarting: tilt down && tilt up"
else
    echo "✅ All services are up to date!"
fi
