#!/usr/bin/env bash
# Fast, lightweight Fuzzel-based Emoji Picker

# If fuzzel is already open, toggle it closed
if pkill -x fuzzel; then
  exit 0
fi

CACHE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/fuzzel-emoji.txt"

# Build cache if missing
if [ ! -s "$CACHE_FILE" ]; then
  mkdir -p "$(dirname "$CACHE_FILE")"
  if [ -f /usr/share/rofi-emoji/all_emojis.txt ]; then
    awk -F'\t' '{
      emoji = $1
      desc = $4
      kw = $5
      if (emoji != "" && desc != "") {
        if (kw != "")
          printf "%s  %s  (%s)\n", emoji, desc, kw
        else
          printf "%s  %s\n", emoji, desc
      }
    }' /usr/share/rofi-emoji/all_emojis.txt > "$CACHE_FILE"
  fi
fi

[ -s "$CACHE_FILE" ] || exit 1

chosen=$(fuzzel --dmenu -p "Emoji: " -w 50 -l 15 < "$CACHE_FILE")
[ -n "$chosen" ] || exit 0

emoji=$(awk '{print $1}' <<< "$chosen")
[ -n "$emoji" ] || exit 0

# Copy to clipboard
wl-copy "$emoji"

# Type directly into the active window after short unmap delay
sleep 0.08
wtype "$emoji" 2>/dev/null || true

