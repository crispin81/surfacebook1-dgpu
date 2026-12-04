#!/bin/bash
# Scan QR Code: a touch camera app for the rear camera (needs it working:
# linux-surface kernel, or touch-camera/install.sh). Installs for the
# current user; the packages it needs are listed if missing.
set -euo pipefail
cd "$(dirname "$0")"
[[ $EUID -ne 0 ]] || { echo "Run this as your own user, not root." >&2; exit 1; }

missing=()
for pkg in libcamera gst-plugin-libcamera gst-plugins-good gtk4 libadwaita python-gobject zbar wl-clipboard; do
  pacman -Q "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
done
if ((${#missing[@]})); then
  echo "Missing packages: ${missing[*]}" >&2
  echo "  sudo pacman -S --needed ${missing[*]}" >&2
  exit 1
fi

d=io.github.crispin81.QrScan
install -Dm755 qr-scan "$HOME/.local/bin/qr-scan"
install -Dm644 $d.desktop "$HOME/.local/share/applications/$d.desktop"
echo "Scan QR Code installed (app launcher, or run qr-scan)."
