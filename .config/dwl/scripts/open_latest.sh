#!/usr/bin/env bash
# Open latest screenshot in swappy (or close if already open)
pids=$(pidof swappy || true)

if [[ -z "$pids" ]]; then
  if [[ -f /tmp/latest-screenshot.png ]]; then
    swappy -f /tmp/latest-screenshot.png
  else
    notify-send "No screenshot found" "/tmp/latest-screenshot.png does not exist"
  fi
else
  pkill swappy
fi

