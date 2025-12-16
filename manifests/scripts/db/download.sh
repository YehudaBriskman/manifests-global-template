#!/bin/bash
# download.sh - Download/backup database

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config/project.config"

# Load environment variables if .env file exists
if [ -f ".env.tilt" ]; then
    source .env.tilt
fi

# Create backups directory if it doesn't exist
BACKUP_DIR="manifests/scripts/db/backups"
mkdir -p "$BACKUP_DIR"

# Generate timestamp
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/${DB_NAME}_${TIMESTAMP}.sql"

echo "📥 Downloading database backup..."
echo "   Database: ${DB_NAME}"
echo "   Host: ${DB_HOST}:${DB_PORT}"
echo "   Output: $BACKUP_FILE"
echo ""

# Create backup
PGPASSWORD=${DB_PASSWORD} pg_dump \
    -h ${DB_HOST} \
    -p ${DB_PORT} \
    -U ${DB_USER} \
    -d ${DB_NAME} \
    --no-owner \
    --no-acl \
    -F p \
    -f "$BACKUP_FILE"

# Compress the backup
echo "🗜️  Compressing backup..."
gzip "$BACKUP_FILE"
BACKUP_FILE="${BACKUP_FILE}.gz"

# Get file size
SIZE=$(ls -lh "$BACKUP_FILE" | awk '{print $5}')

echo ""
echo "✅ Backup completed successfully!"
echo "   File: $BACKUP_FILE"
echo "   Size: $SIZE"
echo ""
echo "To restore this backup, run:"
echo "   ./manifests/scripts/db/restore.sh $BACKUP_FILE"
echo ""

# Clean up old backups (keep last 10)
echo "🧹 Cleaning up old backups (keeping last 10)..."
cd "$BACKUP_DIR"
ls -t *.sql.gz 2>/dev/null | tail -n +11 | xargs -r rm
cd - > /dev/null

echo "✅ Cleanup completed!"
