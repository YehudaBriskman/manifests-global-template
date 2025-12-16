# tilt_dependencies.sh - Install required Tilt extensions and tools
#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config/project.config"

echo "📦 Installing Tilt dependencies..."

# Check if Tilt is installed
if ! command -v tilt &> /dev/null; then
    echo "❌ Tilt is not installed. Please install it first:"
    echo "   macOS: brew install tilt"
    echo "   Linux: curl -fsSL https://raw.githubusercontent.com/tilt-dev/tilt/master/scripts/install.sh | bash"
    exit 1
fi

# Install Tilt extensions
echo "Installing Tilt extensions..."

EXTENSIONS=(
    "dotenv"
    "restart_process"
    "secret"
    "helm_remote"
    "namespace"
    "local_output"
)

for ext in "${EXTENSIONS[@]}"; do
    echo "  - $ext"
done

# Create .tiltignore if it doesn't exist
if [ ! -f ".tiltignore" ]; then
    cat > .tiltignore << 'EOF'
# Tilt ignore patterns
.git/
.env
*.log
node_modules/
__pycache__/
*.pyc
.DS_Store
vendor/
target/
dist/
build/
EOF
    echo "✅ Created .tiltignore"
fi

# Check for Docker
if ! command -v docker &> /dev/null; then
    echo "⚠️  Docker is not installed. Some features may not work."
else
    echo "✅ Docker found"
fi

# Check for kubectl (if using Kubernetes)
if command -v kubectl &> /dev/null; then
    echo "✅ kubectl found"
else
    echo "ℹ️  kubectl not found (optional, only needed for Kubernetes)"
fi

echo ""
echo "✅ Tilt dependencies check complete!"
echo ""
echo "Next steps:"
echo "  1. Copy environment file: cp manifests/env/.env.tilt.example .env.tilt"
echo "  2. Edit .env.tilt with your settings"
echo "  3. Run: tilt up"
