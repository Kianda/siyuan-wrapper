#!/bin/bash

# Check if .env file exists
if [ ! -f .env ]; then
    echo "Error: .env file is missing!"
    echo ""
    echo "Please create a .env file before running this script."
    echo ""
    echo "You can use .env.example as a template => cp .env.example .env"
    exit 1
fi

source .env

DIR_SIZE=$(du -sk "./workspace" | cut -f1)

if [ "$DIR_SIZE" -gt 50 ]; then
    read -r -p "Do you want to perform a backup before start? [y/N]" response
    # Convert to lowercase
    response=${response,,}
    if [[ "$response" =~ ^y ]]; then
        echo "Starting backup..."
        ./cmd_backup.sh
    fi
fi

USER_PUID=$(id -u) USER_GUID=$(id -g) docker compose up -d --force-recreate

echo ""
echo -n "Waiting for SiYuan to boot-up"
LOCK_FILE="./workspace/.lock"
TIMEOUT_SECONDS=60
ELAPSED=0
while [ ! -f "$LOCK_FILE" ]; do
    if [ "$ELAPSED" -ge "$TIMEOUT_SECONDS" ]; then
        echo "Error: Timed out after ${TIMEOUT_SECONDS}s."
        exit 1
    fi
    sleep 1
    ((ELAPSED++))
    # Waiting feedback
    echo -n "."
done

sleep 1
echo ""
echo "SiYuan is ready!"
echo ""

# Search and print version
VERSION=$(grep -oP '"kernelVersion": "\K[^"]+' "./workspace/conf/conf.json")
LATEST_VERSION=$(curl -s https://api.github.com/repos/siyuan-note/siyuan/releases/latest | grep -oP '"tag_name": "v\K(.*)(?=")')
if [ "${VERSION}" == "${LATEST_VERSION}" ]; then
    echo "You have the latest version! ${VERSION}"   
else
    echo "Your version: ${VERSION}"
    echo "Latest version: ${LATEST_VERSION}" 
fi

echo ""
echo "Access at: http://localhost:${HOST_PORT:-6806}"
echo ""