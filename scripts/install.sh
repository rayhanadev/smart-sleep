#!/bin/bash
# Installs the smart-sleep LaunchDaemon. Run with sudo.
#
# From a checkout:  sudo bash scripts/install.sh
# Or straight off GitHub:
#   curl -fsSL https://raw.githubusercontent.com/rayhanadev/smart-sleep/main/scripts/install.sh | sudo bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "error: this needs root — rerun with sudo" >&2
    exit 1
fi

LABEL="com.rayhanadev.smart-sleep"
PLIST="/Library/LaunchDaemons/$LABEL.plist"
BIN="/usr/local/bin/smart-sleep"
RAW="https://raw.githubusercontent.com/rayhanadev/smart-sleep/main/src"

# running from a checkout? use the local files; otherwise fetch them from GitHub
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-.}")" && pwd)"
if [[ -f "$SCRIPT_DIR/../src/smart-sleep.sh" ]]; then
    SRC_DIR="$SCRIPT_DIR/../src"
else
    SRC_DIR="$(mktemp -d)"
    trap 'rm -rf "$SRC_DIR"' EXIT
    echo "fetching smart-sleep from GitHub..."
    curl -fsSL "$RAW/smart-sleep.sh" -o "$SRC_DIR/smart-sleep.sh"
    curl -fsSL "$RAW/$LABEL.plist" -o "$SRC_DIR/$LABEL.plist"
fi

mkdir -p /usr/local/bin
install -o root -g wheel -m 755 "$SRC_DIR/smart-sleep.sh" "$BIN"
install -o root -g wheel -m 644 "$SRC_DIR/$LABEL.plist" "$PLIST"

# restart cleanly if already installed
launchctl bootout "system/$LABEL" 2>/dev/null || true
launchctl bootstrap system "$PLIST"

echo "smart-sleep installed and running."
