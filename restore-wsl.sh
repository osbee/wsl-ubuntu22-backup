#!/bin/bash

echo "WSL Ubuntu 22.04 Restoration Script"
echo "===================================="

BACKUP_DIR="$(dirname "$0")"

echo "[1/4] Updating package lists..."
sudo apt-get update -qq

echo "[2/4] Restoring installed packages..."
if [ -f "$BACKUP_DIR/packages.txt" ]; then
    sudo dpkg --set-selections < "$BACKUP_DIR/packages.txt"
    sudo apt-get dselect-upgrade -y
else
    echo "Warning: packages.txt not found, skipping package restore"
fi

echo "[3/4] Restoring configuration files..."
if [ -d "$BACKUP_DIR/config" ]; then
    cp -r "$BACKUP_DIR/config/"* "$HOME/" 2>/dev/null || true
fi

echo "[4/4] Setting up Python environment..."
if command -v python3 &> /dev/null; then
    python3 -m pip install --upgrade pip
    python3 -m pip install virtualenv
fi

echo ""
echo "Restoration complete!"
echo "Restart WSL: wsl --shutdown && wsl -d Ubuntu-22.04"
