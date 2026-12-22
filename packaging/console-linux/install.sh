#!/bin/sh
# Installs or upgrades the Guardian 3.0 console on Linux: the program in
# /usr/local/bin and "Guardian Console" in the applications menu. The settings
# stay in each user's ~/.config/guardian. Remove it with: sudo ./install.sh --uninstall
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
BIN=/usr/local/bin/guardian-console
DESKTOP=/usr/local/share/applications/guardian-console.desktop
ICON=/usr/local/share/pixmaps/guardian-console.png

if [ "$(id -u)" -ne 0 ]; then
    echo "Run as root: sudo $0" >&2
    exit 1
fi

if [ "${1:-}" = "--uninstall" ]; then
    rm -f "$BIN" "$DESKTOP" "$ICON"
    echo "Guardian console removed (the users' settings in ~/.config/guardian are kept)."
    exit 0
fi

install -D -m 0755 "$HERE/guardian-console" "$BIN"
install -D -m 0644 "$HERE/guardian-console.desktop" "$DESKTOP"
install -D -m 0644 "$HERE/guardian-console.png" "$ICON"
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q /usr/local/share/applications || true
fi
echo "Guardian console installed: \"Guardian Console\" in the applications menu, or guardian-console in a terminal."
