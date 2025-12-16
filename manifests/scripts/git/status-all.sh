#!/bin/bash
# status-all.sh - Check git status for all services

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config/project.config"

echo "📊 Checking status of all service repositories..."
echo ""

# Parse services from config
IFS=' ' read -ra SERVICES_ARRAY <<< "${SERVICES//\"/}"

# Check status for each service
for service in "${SERVICES_ARRAY[@]}"; do
    TARGET_DIR="services/${service}"
    
    if [ ! -d "$TARGET_DIR" ]; then
        echo "❌ ${service}: directory not found"
        echo ""
        continue
    fi
    
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "📁 ${service}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    cd "$TARGET_DIR"
    
    # Get current branch
    CURRENT_BRANCH=$(git branch --show-current)
    echo "Branch: ${CURRENT_BRANCH}"
    
    # Check for uncommitted changes
    if ! git diff-index --quiet HEAD -- 2>/dev/null; then
        echo "Status: 🔴 Uncommitted changes"
        git status --short
    else
        echo "Status: ✅ Clean"
    fi
    
    # Check if ahead/behind remote
    git fetch origin &>/dev/null
    LOCAL=$(git rev-parse HEAD)
    REMOTE=$(git rev-parse origin/${CURRENT_BRANCH} 2>/dev/null || echo "")
    
    if [ -n "$REMOTE" ]; then
        if [ "$LOCAL" != "$REMOTE" ]; then
            AHEAD=$(git rev-list --count origin/${CURRENT_BRANCH}..HEAD)
            BEHIND=$(git rev-list --count HEAD..origin/${CURRENT_BRANCH})
            
            if [ "$AHEAD" -gt 0 ]; then
                echo "Remote: ⬆️  ${AHEAD} commit(s) ahead"
            fi
            if [ "$BEHIND" -gt 0 ]; then
                echo "Remote: ⬇️  ${BEHIND} commit(s) behind"
            fi
        else
            echo "Remote: ✅ Up to date"
        fi
    else
        echo "Remote: ⚠️  Not tracked"
    fi
    
    # Latest commit
    LAST_COMMIT=$(git log -1 --pretty=format:"%h - %s (%cr)" 2>/dev/null || echo "No commits")
    echo "Latest: ${LAST_COMMIT}"
    
    cd ../..
    echo ""
done

echo "✅ Status check complete!"
