#!/usr/bin/env bash
# dwl startup script
# Launched by: dwl -s ~/.config/dwl/autostart.sh

# 1. Environment
export XDG_CURRENT_DESKTOP=dwl
export XDG_SESSION_TYPE=wayland
export XDG_SESSION_DESKTOP=dwl
export QT_QPA_PLATFORM=wayland

# 2. Update D-Bus & Systemd User environment with Wayland socket
if which dbus-update-activation-environment >/dev/null 2>&1; then
  dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE
fi
systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE 2>/dev/null || true

# Finalize UWSM session if launched via uwsm
if [ -n "$UWSM_FINAL_ID" ] || [ -n "$UWSM_EXEC" ]; then
  uwsm finalize WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE 2>/dev/null || true
fi

# Helper: launch background service under UWSM background scope if session is active
uwsm_app() {
  local app_name="$1"
  shift
  if command -v uwsm >/dev/null 2>&1 && { [ -n "$UWSM_FINAL_ID" ] || [ -n "$UWSM_EXEC" ]; }; then
    uwsm app -s b -t scope -a "$app_name" -- "$@" &
  else
    "$@" &
  fi
}

# 3. Ensure Foot server daemon is running and attached to this Wayland display
if systemctl --user is-enabled foot-server.service >/dev/null 2>&1; then
  systemctl --user restart foot-server 2>/dev/null || true
else
  pkill -x foot || true
  uwsm_app foot-server foot --server
fi

# 4. Configure multi-monitor layout via wlr-randr
if wlr-randr 2>/dev/null | grep -q "HDMI-A-1"; then
  wlr-randr --output eDP-1 --mode 1920x1080@144Hz --pos 0,0 \
            --output HDMI-A-1 --mode 1366x768@59.79Hz --pos 1920,0 2>/dev/null || true
else
  wlr-randr --output eDP-1 --mode 1920x1080@144Hz --pos 0,0 2>/dev/null || true
fi

# 5. Wallpaper
if [ -f "$HOME/Pictures/wallpapers/wallpaper.jpg" ]; then
  pkill -x wbg 2>/dev/null || true
  uwsm_app wallpaper wbg "$HOME/Pictures/wallpapers/wallpaper.jpg"
fi

# 6. Clipboard history
uwsm_app cliphist-text wl-paste --type text --watch cliphist store
uwsm_app cliphist-image wl-paste --type image --watch cliphist store

# 8. Notifications
uwsm_app swaync swaync

# 9. Authentication agent
if [ -f /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 ]; then
  uwsm_app polkit-agent /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1
fi

# 10. Essential daemons
uwsm_app hypridle hypridle
uwsm_app udiskie udiskie --no-tray

# 11. Start status updater loop for somebar
uwsm_app somebar-status "$HOME/.config/dwl/scripts/status.sh"

# 12. Hand over stdout/stdin to somebar
exec somebar
