#!/bin/bash

set -e

TARGET="/usr/bin/omarchy-menu-emoji-insert"
BACKUP="/usr/bin/omarchy-menu-emoji-insert.omarchy-backup"

if [[ $EUID -eq 0 ]]; then
    echo "Do not run this script with sudo."
    echo "Run: ./uninstall.sh"
    exit 1
fi

if [[ ! -f "$BACKUP" ]]; then
    echo "No backup found."
    echo "Nothing to restore."
    exit 1
fi

echo "Restoring original Omarchy emoji insertion script..."

sudo cp "$BACKUP" "$TARGET"
sudo chmod 755 "$TARGET"

echo "Original script restored."