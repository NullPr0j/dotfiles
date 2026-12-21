#!/usr/bin/env bash
if pkill -x fuzzel; then
  exit 0
fi
item=$(cliphist list | fuzzel --dmenu -p 'Delete item: ')
[ -n "$item" ] || exit 0
cliphist delete <<< "$item"

