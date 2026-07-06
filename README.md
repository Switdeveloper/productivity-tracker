# Productivity Tracker

A silent, self-hosted productivity tracker that captures your screen activity every 30 seconds and logs active window titles. Runs completely hidden — no tray icon, no notifications, no terminal.

Designed for **personal use only** — to help you understand your own computer habits and improve focus.

---

## ⚠️ Legal & Ethical Notice

This software is intended **only** for tracking your own computer activity on devices you own. Installing it on someone else's device without their explicit consent is:

- **Illegal** in most jurisdictions (unauthorized computer monitoring)
- **Unethical** — violates privacy and trust

The author assumes no liability for misuse.

---

## How It Works

| Component | Description |
|-----------|-------------|
| `tracker.sh` | Runs as a systemd user service. Every 30 seconds: takes a screenshot + logs the active window title |
| `view-activity.sh` | Password-gated viewer — opens the captures folder and activity log when correct password is entered |
| `productivity.service` | Systemd user service — starts the tracker on every login |
| `Review Activity.desktop` | Desktop shortcut on your Desktop — double-click to enter password and review |

### File Locations

```
~/.config/.sysmod/
├── tracker.sh              ← The capture script (runs in background)
├── view-activity.sh        ← Password-gated viewer
├── .password_hash          ← Your password (SHA-256 hashed)
├── captures/               ← All screenshots (PNG, 30s intervals)
│   ├── 2026-07-05_080001.png
│   ├── 2026-07-05_080031.png
│   └── ...
├── activity.log            ← CSV: timestamp | active window title
│   └── service/
└── productivity.service    ← systemd service definition
```

### Once Installed

- **Starts automatically** on every boot — zero interaction
- **No visible signs** — no icon, no window, no notifications
- **Silent** — runs in the background, never interrupts you
- **Password protected** — only you can access the data via the desktop shortcut

---

## Installation

### Prerequisites

Your system needs:
- Linux with X11 (Wayland is not supported)
- A display manager (GNOME, KDE, XFCE, etc.)

### One-Command Install

```bash
git clone https://github.com/Switdeveloper/productivity-tracker.git
cd productivity-tracker
bash install.sh
```

The installer will:
1. Ask for your password (sudo) → to install `scrot`, `xdotool`, and `zenity`
2. Prompt for a **tracker password** → used to protect your activity data
3. Create all directories and files
4. Enable the systemd service → auto-starts on every boot
5. Start the tracker immediately
6. Place a **Review Activity** shortcut on your Desktop

### What Gets Installed

```
scrot         → Command-line screenshot tool
xdotool       → Gets the active window title
zenity        → Password dialog (GUI popup for password)
```

---

## Usage

### Review Your Activity

1. Double-click **Review Activity** on your Desktop
2. Enter your password
3. File manager opens with all screenshots + activity log opens

### Wrong password?

The dialog closes instantly and returns you to the desktop. No error message, no indication of what happened.

### Check If Tracker Is Running

```bash
systemctl --user status productivity.service
```

### Stop Tracking (Temporary)

```bash
systemctl --user stop productivity.service
```

The tracker stops until you start it again or reboot.

### Start Tracking Again

```bash
systemctl --user start productivity.service
```

---

## Uninstall

Run the install script with the uninstall flag:

```bash
bash install.sh --uninstall
```

Or manually:

```bash
systemctl --user disable productivity.service
systemctl --user stop productivity.service
rm -rf ~/.config/.sysmod
rm ~/.config/systemd/user/productivity.service
rm ~/Desktop/Review\ Activity.desktop
systemctl --user daemon-reload
```

---

## FAQ

### Does this work on Wayland?

**No.** `scrot` and `xdotool` rely on X11. Wayland support requires different tools (`grim` for screenshots, `wlrctl` or `ydotool` for window titles). Contributions welcome.

### Can I change the capture interval?

Edit `~/.config/.sysmod/tracker.sh` and change the `sleep 30` line to your desired interval (in seconds). Then restart:

```bash
systemctl --user restart productivity.service
```

### Can I change the password?

Delete the hash file and reinstall:

```bash
rm ~/.config/.sysmod/.password_hash
bash install.sh
```

### How much disk space will this use?

Approximately 2,880 screenshots per day (every 30 seconds). At ~100-300 KB each, that's roughly **300-900 MB per day**. The script does **not** auto-clean old captures — you must delete them manually.

### Is the data encrypted?

No. The password only protects **access via the desktop shortcut**. Anyone with direct filesystem access (root, or who knows where to look) can read the files. The password hash is SHA-256 — a one-way hash, so the original password cannot be recovered from it.

### Can this be detected?

The tracker runs as a systemd user service. It shows up in:
- `systemctl --user list-units`
- `ps aux`
- `htop`

A technically savvy user could find it. This is a productivity tool, not rootkit malware.

---

## Troubleshooting

### "DISPLAY variable not set" errors

Make sure the service is installed correctly. The service file sets `DISPLAY=:0` and `XAUTHORITY`. If you use a different display (`:1`, `:2`), edit:

```bash
nano ~/.config/systemd/user/productivity.service
```

Change `Environment=DISPLAY=:0` to your display number, then restart:

```bash
systemctl --user daemon-reload
systemctl --user restart productivity.service
```

### "scrot: command not found"

The installer should handle this, but you can manually install:

```bash
# Ubuntu/Debian
sudo apt install scrot xdotool zenity

# Fedora
sudo dnf install scrot xdotool zenity

# Arch
sudo pacman -S scrot xdotool zenity
```

### Password dialog doesn't appear

Ensure `zenity` or `kdialog` is installed. The installer installs `zenity` automatically.

---

## Project Structure

```
productivity-tracker/
├── README.md              ← This file
├── install.sh             ← Self-installing script (run this)
├── src/
│   ├── tracker.sh         ← The capture loop script
│   ├── view-activity.sh   ← Password-gated viewer script
│   └── productivity.service ← systemd service definition
```

---

## License

MIT — Do what you want, but don't use it to spy on others.
