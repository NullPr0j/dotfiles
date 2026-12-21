#!/usr/bin/env bash
set -euo pipefail

getTargetDirectory() {
  test -f "${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs" &&
    . "${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs"
  echo "${XDG_SCREENSHOTS_DIR:-${XDG_PICTURES_DIR:-$HOME/Pictures}}/Screenshots"
}

notify_cmd="notify-send"

take_screenshot() {
  local type=$1
  local dir
  dir=$(getTargetDirectory)
  mkdir -p "$dir"
  local file="screenshot_grim_$(date +%Y%m%d_%H%M%S).png"
  local filepath="$dir/$file"

  if [[ "$type" == "full" ]]; then
    grim "$filepath"
  elif [[ "$type" == "area" ]]; then
    grim -g "$(slurp)" "$filepath"
  elif [[ "$type" == "monitor" ]]; then
    grim -g "$(slurp -o)" "$filepath"
  else
    echo "Invalid screenshot type"
    exit 1
  fi

  wl-copy --type image/png < "$filepath"
  cp "$filepath" "/tmp/latest-screenshot.png"
  $notify_cmd "Screenshot taken" "Saved as $file and copied to clipboard"
}

case "${1:-}" in
  -f) take_screenshot "full" ;;
  -a) take_screenshot "area" ;;
  -m) take_screenshot "monitor" ;;
  *)
    echo "Usage: $0 [-f|-a|-m]"
    echo "  -f: Full screen"
    echo "  -a: Area select (slurp)"
    echo "  -m: Monitor select"
    exit 1
    ;;
esac

exit 0

