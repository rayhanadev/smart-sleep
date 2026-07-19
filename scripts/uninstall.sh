#!/bin/bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "error: this needs root — rerun with sudo" >&2
    exit 1
fi

LABEL="com.rayhanadev.smart-sleep"

launchctl bootout "system/$LABEL" 2>/dev/null || true
rm -f "/Library/LaunchDaemons/$LABEL.plist" /usr/local/bin/smart-sleep
pmset -a disablesleep 0

echo "smart-sleep removed, sleep behavior back to normal."
