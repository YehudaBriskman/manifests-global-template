#!/bin/bash
# clone-all.sh - Clone all related service repositories

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config/project.config"

echo "📦 Cloning all service repositories..."
echo "   Organization: ${GIT_ORG}"
echo ""

# Parse services from config
IFS=' ' read -ra SERVICES_ARRAY <<< "${SERVICES//\"/}"

# Create services directory if it doesn't exist
mkdir -p services

# Clone each service
for service in "${SERVICES_ARRAY[@]}"; do
    REPO_URL="${GIT_BASE_URL}/${PROJECT_NAME}-${service}.git"
    TARGET_DIR="services/${service}"
    
    if [ -d "$TARGET_DIR" ]; then
        echo "⏭️  Skipping ${service} (already exists)"
    else
        echo "📥 Cloning ${service}..."
        git clone "$REPO_URL" "$TARGET_DIR"
        echo "✅ ${service} cloned"
    fi
    echo ""
done

echo "✅ All repositories cloned successfully!"
echo ""
echo "Next steps:"
echo "  1. Run: ./manifests/scripts/git/setup-all.sh"
echo "  2. Install dependencies for each service"
echo "  3. Run: tilt up"
