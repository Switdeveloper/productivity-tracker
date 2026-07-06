#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

BASE_DIR="$HOME/.config/.sysmod"
CAPTURES_DIR="$BASE_DIR/captures"
SERVICE_DIR="$HOME/.config/systemd/user"
SERVICE_FILE="$SERVICE_DIR/productivity.service"
DESKTOP_FILE="$HOME/Desktop/Review Activity.desktop"
SRC_DIR="$(cd "$(dirname "$0")" && pwd)/src"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}   Productivity Tracker — Installer${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

detect_package_manager() {
    if command -v apt &>/dev/null; then
        echo "apt"
    elif command -v dnf &>/dev/null; then
        echo "dnf"
    elif command -v yum &>/dev/null; then
        echo "yum"
    elif command -v pacman &>/dev/null; then
        echo "pacman"
    elif command -v zypper &>/dev/null; then
        echo "zypper"
    else
        echo "unknown"
    fi
}

install_dependencies() {
    echo -e "${YELLOW}[*] Checking dependencies...${NC}"

    PKG_MANAGER=$(detect_package_manager)
    MISSING=""

    for cmd in scrot xdotool; do
        if ! command -v $cmd &>/dev/null; then
            MISSING="$MISSING $cmd"
        fi
    done

    if ! command -v zenity &>/dev/null && ! command -v kdialog &>/dev/null; then
        MISSING="$MISSING zenity"
    fi

    if [ -n "$MISSING" ]; then
        echo -e "${YELLOW}[*] Installing missing packages: $MISSING${NC}"

        case $PKG_MANAGER in
            apt)
                sudo apt update -qq
                sudo apt install -y scrot xdotool zenity
                ;;
            dnf|yum)
                sudo $PKG_MANAGER install -y scrot xdotool zenity
                ;;
            pacman)
                sudo pacman -Sy --noconfirm scrot xdotool zenity
                ;;
            zypper)
                sudo zypper install -y scrot xdotool zenity
                ;;
            *)
                echo -e "${RED}[!] Could not detect package manager.${NC}"
                echo "Install manually: scrot, xdotool, and zenity"
                exit 1
                ;;
        esac

        echo -e "${GREEN}[+] Dependencies installed${NC}"
    else
        echo -e "${GREEN}[+] All dependencies already present${NC}"
    fi
}

set_password() {
    echo ""
    echo -e "${YELLOW}[*] Set a password to protect your activity data${NC}"

    if command -v zenity &>/dev/null; then
        while true; do
            PASSWORD=$(zenity --password --title="Set Password" 2>/dev/null)
            if [ -z "$PASSWORD" ]; then
                echo -e "${RED}[!] Password is required.${NC}"
                exit 1
            fi

            CONFIRM=$(zenity --password --title="Confirm Password" 2>/dev/null)
            if [ "$PASSWORD" != "$CONFIRM" ]; then
                zenity --error --text="Passwords do not match. Try again." 2>/dev/null
            else
                break
            fi
        done
    else
        echo -e "${YELLOW}Enter password (blind input):${NC}"
        read -s PASSWORD
        echo ""
        if [ -z "$PASSWORD" ]; then
            echo -e "${RED}[!] Password is required.${NC}"
            exit 1
        fi
        echo -e "${YELLOW}Confirm password:${NC}"
        read -s CONFIRM
        echo ""
        if [ "$PASSWORD" != "$CONFIRM" ]; then
            echo -e "${RED}[!] Passwords do not match.${NC}"
            exit 1
        fi
    fi

    HASH=$(echo -n "$PASSWORD" | sha256sum | cut -d' ' -f1)
    echo "$HASH" > "$BASE_DIR/.password_hash"
    echo -e "${GREEN}[+] Password set${NC}"
}

create_directories() {
    mkdir -p "$BASE_DIR"
    mkdir -p "$CAPTURES_DIR"
    mkdir -p "$SERVICE_DIR"
    echo -e "${GREEN}[+] Directories created${NC}"
}

install_files() {
    cp "$SRC_DIR/tracker.sh" "$BASE_DIR/tracker.sh"
    cp "$SRC_DIR/view-activity.sh" "$BASE_DIR/view-activity.sh"
    chmod +x "$BASE_DIR/tracker.sh"
    chmod +x "$BASE_DIR/view-activity.sh"
    echo -e "${GREEN}[+] Tracker scripts installed${NC}"

    sed "s|%h|$HOME|g" "$SRC_DIR/productivity.service" > "$SERVICE_FILE"
    chmod 644 "$SERVICE_FILE"
    echo -e "${GREEN}[+] Systemd service installed${NC}"
}

install_desktop_shortcut() {
    mkdir -p "$HOME/Desktop"

    cat > "$DESKTOP_FILE" << EOF
[Desktop Entry]
Type=Application
Name=Review Activity
Comment=
Exec=$BASE_DIR/view-activity.sh
Icon=utilities-log-viewer
Terminal=false
Categories=Utility;
EOF

    chmod +x "$DESKTOP_FILE"
    echo -e "${GREEN}[+] Desktop shortcut created: ~/Desktop/Review Activity.desktop${NC}"
}

enable_service() {
    systemctl --user daemon-reload 2>/dev/null
    systemctl --user enable productivity.service 2>/dev/null
    systemctl --user restart productivity.service 2>/dev/null
    echo -e "${GREEN}[+] Service enabled — starts automatically on boot${NC}"
}

print_summary() {
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}   Installation Complete${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "  Tracker is running:    ${GREEN}NOW${NC}"
    echo -e "  Auto-start on boot:    ${GREEN}YES${NC}"
    echo -e "  Screenshots saved to:  ${YELLOW}$CAPTURES_DIR${NC}"
    echo -e "  Activity log:          ${YELLOW}$BASE_DIR/activity.log${NC}"
    echo ""
    echo -e "  To review your activity:"
    echo -e "    Double-click ${YELLOW}~/Desktop/Review Activity${NC} → enter password"
    echo ""
    echo -e "  To stop:"
    echo -e "    ${YELLOW}systemctl --user stop productivity.service${NC}"
    echo ""
    echo -e "  To uninstall completely:"
    echo -e "    ${YELLOW}systemctl --user disable productivity.service${NC}"
    echo -e "    ${YELLOW}rm -rf $BASE_DIR${NC}"
    echo -e "    ${YELLOW}rm $SERVICE_FILE${NC}"
    echo -e "    ${YELLOW}systemctl --user daemon-reload${NC}"
    echo ""

    if [ -f "$BASE_DIR/.password_hash" ]; then
        echo -e "  ${GREEN}✓ Password protection active${NC}"
    fi
}

uninstall() {
    echo -e "${YELLOW}[*] Uninstalling...${NC}"
    systemctl --user disable productivity.service 2>/dev/null || true
    systemctl --user stop productivity.service 2>/dev/null || true
    rm -f "$SERVICE_FILE"
    rm -f "$HOME/Desktop/Review Activity.desktop"
    rm -rf "$BASE_DIR"
    systemctl --user daemon-reload 2>/dev/null
    echo -e "${GREEN}[+] Uninstalled${NC}"
    exit 0
}

if [ "$1" = "--uninstall" ] || [ "$1" = "-u" ]; then
    uninstall
fi

install_dependencies
create_directories
set_password
install_files
enable_service
install_desktop_shortcut
print_summary
