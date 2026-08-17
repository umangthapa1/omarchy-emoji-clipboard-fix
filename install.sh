#!/bin/bash

set -e

TARGET="/usr/bin/omarchy-menu-emoji-insert"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/bin/omarchy-menu-emoji-insert"
BACKUP="/usr/bin/omarchy-menu-emoji-insert.omarchy-backup"

echo "Omarchy Emoji Clipboard Fix"
echo

if [[ $EUID -eq 0 ]]; then
    echo "Do not run this script with sudo."
    echo "Run: ./install.sh"
    exit 1
fi

if ! command -v wl-copy >/dev/null 2>&1; then
    echo "Error: wl-copy is not installed."
    echo "Install it with:"
    echo "  sudo pacman -S wl-clipboard"
    exit 1
fi

if ! command -v wtype >/dev/null 2>&1; then
    echo "Error: wtype is not installed."
    echo "Install it with:"
    echo "  sudo pacman -S wtype"
    exit 1
fi

if [[ ! -f "$TARGET" ]]; then
    echo "Error: $TARGET was not found."
    echo "This fix is intended for Omarchy."
    exit 1
fi

if [[ ! -f "$BACKUP" ]]; then
    echo "Creating backup..."
    sudo cp "$TARGET" "$BACKUP"
else
    echo "Backup already exists:"
    echo "  $BACKUP"
fi

echo "Installing fixed emoji insertion script..."

sudo install -m 755 "$SOURCE" "$TARGET"

echo
echo "Done."
echo
echo "Test with:"
echo "  Super + Ctrl + E"
echo
echo "Select an emoji, then press Ctrl + V."