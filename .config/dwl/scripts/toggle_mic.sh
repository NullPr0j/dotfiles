#!/usr/bin/env bash
# Toggle microphone mute with instant OSD notification and bar refresh

wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle

mic_raw=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)
if [[ "$mic_raw" =~ \[MUTED\] ]]; then
  notify-send -t 1200 -h string:x-canonical-private-synchronous:mic_notif -u low "Microphone" "Muted "
else
  notify-send -t 1200 -h string:x-canonical-private-synchronous:mic_notif -u low "Microphone" "Unmuted "
fi

# Instantly trigger somebar status update
pkill -USR1 -f "dwl/scripts/status.sh" 2>/dev/null || true

