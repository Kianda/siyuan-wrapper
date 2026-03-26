#!/bin/bash

# Stop the container
./cmd_stop.sh

# Load config
source .env

# Append / if missing, do nothing if present
BACKUP_DIR="${BACKUP_DIR%/}/"
# Ensure it exists
mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +"%Y%m%d%H%M%S")
SOURCE_DIR="./workspace"  # Change this to your actual data path

# Search version
VERSION=$(grep -oP '"kernelVersion": "\K[^"]+' "./workspace/conf/conf.json")
if [ -z "$VERSION" ]; then
    VERSION="0"
fi

ARCHIVE_NAME="${TIMESTAMP}_siyuan_v${VERSION}_backup.tar.gz"

# Execute
tar -cvzf "./${ARCHIVE_NAME}.tmp" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"
mv "./${ARCHIVE_NAME}.tmp" "${BACKUP_DIR}${ARCHIVE_NAME}"
SIZE_MB=$(du -m "${BACKUP_DIR}${ARCHIVE_NAME}" | cut -f1)

echo ""
echo "'${ARCHIVE_NAME}' (${SIZE_MB}MB) saved into '${BACKUP_DIR}'"
echo ""

KEEP_COUNT=${BACKUPS_KEEP_COUNT}
# If KEEP_COUNT is null/empty, set it to 0 (keep all) to be safe
if [ -z "$KEEP_COUNT" ]; then
    KEEP_COUNT=0
fi

if [ "$KEEP_COUNT" -le 0 ]; then
    echo "Keeping ALL backups! (rotation disabled)"
else
    # 2. Proceed with rotation logic
    cd "$BACKUP_DIR" || exit

    count=$(find . -maxdepth 1 -name "*.tar.gz" -type f | wc -l)

    if [ "$count" -gt "$KEEP_COUNT" ]; then
        echo "Found $count backups. Keeping latest $KEEP_COUNT..."
        # Sort by time (newest first), skip the first N, delete the rest
        ls -t *.tar.gz | tail -n +$((KEEP_COUNT + 1)) | xargs -d '\n' rm --
    else
        echo "Backup count ($count) is within limit ($KEEP_COUNT). No deletion."
    fi
fi

echo ""
