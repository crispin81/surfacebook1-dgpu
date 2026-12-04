#!/bin/bash
# Surface Book 1 touchscreen, pen and rear camera on a kernel without the
# linux-surface patches (tested on Omarchy's), using only the pieces needed:
#   - ipts: linux-surface's touch/pen driver, as DKMS; iptsd (package)
#     starts from its own udev rule once the device shows up
#   - ov8865: the kernel's rear camera driver plus linux-surface's two
#     stream fixes (without them it sends one frame and stalls), as DKMS
#   - iommu=pt on the kernel command line (Limine), which both need
# The linux-surface kernel already has all of this; the modules are only
# built for kernels whose name ends in -omarchy. Safe to run again: each
# step is skipped once done. Needs a reboot after.
set -euo pipefail
cd "$(dirname "$0")"
[[ $EUID -eq 0 ]] || exec sudo "$0" "$@"
ver=7.2
changed=

pacman -S --needed --noconfirm iptsd libcamera libcamera-ipa pipewire-libcamera gst-plugin-libcamera dkms

for mod in ipts:ipts ov8865:ov8865-surface; do
  dir=${mod%%:*} name=${mod#*:}
  src=/usr/src/$name-$ver
  if ! diff -rq "$dir" "$src" >/dev/null 2>&1; then
    dkms remove "$name/$ver" --all >/dev/null 2>&1 || true
    rm -rf "$src"
    cp -r "$dir" "$src"
    dkms add "$name/$ver"
  fi
  for k in /usr/lib/modules/*-omarchy; do
    [[ -d $k ]] || continue
    k=${k##*/}
    dkms status "$name/$ver" -k "$k" | grep -q installed ||
      { dkms install "$name/$ver" -k "$k"; changed=1; }
  done
done

conf=/etc/limine-entry-tool.d/surface-iommu.conf
if ! cmp -s surface-iommu.conf "$conf"; then
  install -Dm644 surface-iommu.conf "$conf"
  limine-update
  changed=1
fi

if [[ $changed ]] || ! grep -qw 'iommu=pt' /proc/cmdline; then
  echo "Surface Book touch, pen and rear camera set up: reboot to use them"
fi
