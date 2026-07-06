#!/bin/bash
BASE_DIR="$HOME/.config/.sysmod"
HASH_FILE="$BASE_DIR/.password_hash"
CAPTURES_DIR="$BASE_DIR/captures"
LOG_FILE="$BASE_DIR/activity.log"

if [ ! -f "$HASH_FILE" ]; then
    exit 1
fi

STORED_HASH=$(cat "$HASH_FILE")

if command -v zenity &>/dev/null; then
    PASSWORD=$(zenity --password --title="Authentication Required" 2>/dev/null)
elif command -v kdialog &>/dev/null; then
    PASSWORD=$(kdialog --password "Authentication Required" 2>/dev/null)
else
    notify-send "Error" "No password dialog available"
    exit 1
fi

if [ -z "$PASSWORD" ]; then
    exit 0
fi

INPUT_HASH=$(echo -n "$PASSWORD" | sha256sum | cut -d' ' -f1)

if [ "$INPUT_HASH" = "$STORED_HASH" ]; then
    xdg-open "$CAPTURES_DIR" 2>/dev/null
    if [ -f "$LOG_FILE" ]; then
        xdg-open "$LOG_FILE" 2>/dev/null
    fi
else
    :
fi
