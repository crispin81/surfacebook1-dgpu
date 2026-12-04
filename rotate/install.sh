#!/bin/bash
# Auto-rotation for the Surface Book screen, touchscreen and pen (Hyprland),
# on the keyboard base or off it. Installs for the current user, no sudo.
set -euo pipefail
cd "$(dirname "$0")"
[[ $EUID -ne 0 ]] || { echo "Run this as your own user, not root." >&2; exit 1; }
command -v jq >/dev/null || { echo "jq is required: sudo pacman -S jq" >&2; exit 1; }

install -Dm755 surface-rotate "$HOME/.local/bin/surface-rotate"
install -Dm644 surface-rotate.service "$HOME/.config/systemd/user/surface-rotate.service"
systemctl --user daemon-reload
systemctl --user enable surface-rotate.service >/dev/null 2>&1
systemctl --user restart surface-rotate.service
echo "Auto-rotation on. Hold the current rotation: touch ~/.local/state/surface-rotate.lock"
