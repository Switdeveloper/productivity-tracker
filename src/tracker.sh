#!/bin/bash
BASE_DIR="$HOME/.config/.sysmod"
CAPTURES_DIR="$BASE_DIR/captures"
LOG_FILE="$BASE_DIR/activity.log"
PID_FILE="$BASE_DIR/tracker.pid"

mkdir -p "$CAPTURES_DIR"

echo "$$" > "$PID_FILE"

while true; do
    TIMESTAMP=$(date '+%Y-%m-%d_%H%M%S')
    HUMAN_TS=$(date '+%Y-%m-%d %H:%M:%S')

    ACTIVE_WINDOW="unknown"
    if command -v xdotool &>/dev/null; then
        ACTIVE_WINDOW=$(xdotool getactivewindow getwindowname 2>/dev/null || echo "unknown")
    fi

    echo "$HUMAN_TS | $ACTIVE_WINDOW" >> "$LOG_FILE"

    if command -v scrot &>/dev/null; then
        DISPLAY=:0 scrot -q 80 "$CAPTURES_DIR/$TIMESTAMP.png" 2>/dev/null
    elif command -v maim &>/dev/null; then
        DISPLAY=:0 maim "$CAPTURES_DIR/$TIMESTAMP.png" 2>/dev/null
    elif command -v import &>/dev/null; then
        DISPLAY=:0 import -window root "$CAPTURES_DIR/$TIMESTAMP.png" 2>/dev/null
    fi

    sleep 30
done
