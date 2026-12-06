#!/bin/bash
# Remove surfacebook1-dgpu. Leaves the dGPU powered off.
set -uo pipefail
[[ $EUID -eq 0 ]] || exec sudo "$0" "$@"

[[ -x /usr/local/bin/dgpu ]] && /usr/local/bin/dgpu off
systemctl stop dgpu-detach-watch.service 2>/dev/null
systemctl disable --now sb1-dock-thermal.service 2>/dev/null
rm -f /usr/local/bin/dgpu /usr/local/sbin/dgpu-detach-watch /etc/systemd/system/dgpu-detach-watch.service
rm -f /usr/local/sbin/sb1-dock-thermal /etc/systemd/system/sb1-dock-thermal.service
systemctl disable --now sb1-tablet-power.service 2>/dev/null
rm -f /usr/local/sbin/sb1-tablet-power /etc/systemd/system/sb1-tablet-power.service
systemctl disable --now surface-webcam.service 2>/dev/null
rm -f /etc/systemd/system/surface-webcam.service /etc/modprobe.d/surface-webcam.conf \
  /etc/modules-load.d/surface-webcam.conf
systemctl daemon-reload
# Touchscreen, pen and rear camera (touch-camera/)
for name in ipts ov8865-surface; do
  dkms remove "$name/7.2" --all >/dev/null 2>&1
  rm -rf "/usr/src/$name-7.2"
done
if [[ -f /etc/limine-entry-tool.d/surface-iommu.conf ]]; then
  rm -f /etc/limine-entry-tool.d/surface-iommu.conf
  limine-update
fi
# Auto-rotation, Scan QR Code and the on-screen keyboard, installed per user
# (rotate/, qr-scan/, osk/)
if [[ ${SUDO_USER-} ]]; then
  systemctl --user -M "$SUDO_USER@" disable --now surface-rotate.service surface-osk.service 2>/dev/null
  home=$(getent passwd "$SUDO_USER" | cut -d: -f6)
  rm -f "$home/.local/bin/surface-rotate" "$home/.config/systemd/user/surface-rotate.service" \
    "$home/.local/bin/qr-scan" "$home/.local/share/applications/io.github.crispin81.QrScan.desktop" \
    "$home/.local/bin/surface-osk" "$home/.local/bin/surface-osk-toggle" \
    "$home/.config/systemd/user/surface-osk.service"
fi
modprobe -r surfacebook1_dgpu_switch 2>/dev/null
for v in $(dkms status surfacebook1-dgpu 2>/dev/null | sed -n 's|^surfacebook1-dgpu/\([^,]*\),.*|\1|p' | sort -u); do
  dkms remove "surfacebook1-dgpu/$v" --all
  rm -rf "/usr/src/surfacebook1-dgpu-$v"
done
echo "Removed. (If you added /etc/sudoers.d/dgpu, delete it too.)"
