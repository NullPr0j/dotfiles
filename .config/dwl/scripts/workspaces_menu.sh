#!/usr/bin/env bash
# Fullscreen square-grid workspace/tag switcher for dwl via rofi + wtype
if pkill -x rofi; then
  exit 0
fi

THEME="$HOME/.config/rofi/gruvbox.rasi"

items=(
  $'\n1  Term'
  $'󰈹\n2  Web'
  $'\n3  Chat'
  $'󰎈\n4  Tag 4'
  $'󰙯\n5  Discord'
  $'󰲋\n6  Tag 6'
  $'󰲍\n7  Tag 7'
  $'󰲏\n8  Tag 8'
  $'󰲑\n9  Tag 9'
  $'󰊴\n10 Games'
  $'󰖯\n-  Minimize'
  $'󰀲\na  Android'
  $'󰒃\nr  Secret'
  $'󰖣\ns  WhatsApp'
  $'󰕮\n~  All Tags'
)

choice=$(printf "%s\0display\x1f%s\n" \
  "1" "${items[0]}" "2" "${items[1]}" "3" "${items[2]}" "4" "${items[3]}" "5" "${items[4]}" \
  "6" "${items[5]}" "7" "${items[6]}" "8" "${items[7]}" "9" "${items[8]}" "0" "${items[9]}" \
  "minus" "${items[10]}" "a" "${items[11]}" "r" "${items[12]}" "s" "${items[13]}" "grave" "${items[14]}" | \
  rofi -dmenu -i -format s -theme "$THEME" -theme-str '
    window { fullscreen: true; padding: 60px; }
    mainbox { children: [ listview ]; }
    listview { columns: 5; lines: 3; spacing: 20px; }
    element { orientation: vertical; padding: 36px 16px; border: 1px solid; border-color: #3c3836; }
    element-icon { enabled: false; }
    element-text { horizontal-align: 0.5; vertical-align: 0.5; font: "Noto Sans, Symbols Nerd Font 18"; }
  ')

[ -n "$choice" ] || exit 0

# Allow rofi to unmap and release keyboard grab before sending Super+<key>
sleep 0.08
wtype -M logo -k "$choice" -m logo
