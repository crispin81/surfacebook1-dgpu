#!/bin/bash
# On-screen keyboard for tablet mode (Hyprland): squeekboard while the
# keyboard base is off, popping up on its own when you tap a text field.
# Installs for the current user; squeekboard itself is listed if missing.
set -euo pipefail
cd "$(dirname "$0")"
[[ $EUID -ne 0 ]] || { echo "Run this as your own user, not root." >&2; exit 1; }
for pkg in squeekboard socat jq; do pacman -Q $pkg >/dev/null 2>&1 || missing=1; done
[[ -z ${missing-} ]] || {
  echo "Install these first: sudo pacman -S --needed squeekboard socat jq" >&2
  exit 1
}

# squeekboard only shows itself on its own when this is on
gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true
# Its layout comes from GNOME's input sources: use Hyprland's keyboard layout
layout=$(hyprctl getoption input:kb_layout -j 2>/dev/null | jq -r '.str // empty' | cut -d, -f1)
[[ $layout ]] && gsettings set org.gnome.desktop.input-sources sources "[('xkb', '$layout')]"

# Chromium-based browsers only tell an on-screen keyboard about text fields
# with Wayland IME on (fcitx5 uses it too)
for f in "$HOME/.config/brave-flags.conf" "$HOME/.config/chromium-flags.conf"; do
  [[ -f $f ]] || continue
  grep -qx -- '--enable-wayland-ime' "$f" || echo '--enable-wayland-ime' >>"$f"
  grep -qx -- '--wayland-text-input-version=3' "$f" || echo '--wayland-text-input-version=3' >>"$f"
done

install -Dm755 surface-osk "$HOME/.local/bin/surface-osk"
install -Dm755 surface-osk-toggle "$HOME/.local/bin/surface-osk-toggle"
install -Dm644 surface-osk.service "$HOME/.config/systemd/user/surface-osk.service"
systemctl --user daemon-reload
systemctl --user enable surface-osk.service >/dev/null 2>&1
systemctl --user restart surface-osk.service
echo "On-screen keyboard on in tablet mode. Restart your browser for it to pop up there."
