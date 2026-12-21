#!/usr/bin/env bash
# Minimalist, zero-bloat status generator for somebar / dwl
# Uses native sysfs and procfs for near-zero CPU footprint

get_battery() {
  local bat_dir="/sys/class/power_supply/BAT1"
  [ -d "$bat_dir" ] || bat_dir=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1)
  [ -z "$bat_dir" ] && return

  local cap stat ico ac_online=0
  cap=$(< "$bat_dir/capacity")
  stat=$(< "$bat_dir/status")

  for a in /sys/class/power_supply/AC*/online; do
    [ -f "$a" ] && [ "$(< "$a")" -eq 1 ] && ac_online=1 && break
  done

  if [ "$stat" = "Charging" ] || [ "$ac_online" -eq 1 ] || [ "$stat" = "Not charging" ]; then
    ico="󰂄"
  elif [ "$cap" -le 15 ]; then
    ico="󰂃"
  elif [ "$cap" -le 30 ]; then
    ico=""
  elif [ "$cap" -le 60 ]; then
    ico=""
  else
    ico=""
  fi
  printf "%s%% %s" "$cap" "$ico"
}

get_brightness() {
  local bl_dir="/sys/class/backlight/intel_backlight"
  [ -d "$bl_dir" ] || bl_dir=$(ls -d /sys/class/backlight/* 2>/dev/null | head -n1)
  [ -z "$bl_dir" ] && return

  local cur max pct
  cur=$(< "$bl_dir/actual_brightness")
  max=$(< "$bl_dir/max_brightness")
  pct=$(( cur * 100 / max ))
  printf "%s%% 󰃠" "$pct"
}

get_temp() {
  local t_file="/sys/class/thermal/thermal_zone0/temp"
  [ -f "$t_file" ] || return
  local temp=$(( $(< "$t_file") / 1000 ))
  printf "%s°C 󰈸" "$temp"
}

get_memory() {
  local total avail used
  total=$(awk '/MemTotal:/ {print $2}' /proc/meminfo 2>/dev/null)
  avail=$(awk '/MemAvailable:/ {print $2}' /proc/meminfo 2>/dev/null)
  [ -z "$total" ] || [ -z "$avail" ] && return
  used=$(( (total - avail) / 1024 ))
  if [ "$used" -ge 1024 ]; then
    awk -v u="$used" 'BEGIN {printf "%.1fGi 󰍛", u/1024}'
  else
    printf "%sMi 󰍛" "$used"
  fi
}

get_audio_and_bt() {
  local vol_raw vol_pct vol_ico bt_con bt_ico mic_raw mic_ico=""

  # Check bluetooth connection
  bt_con=$(bluetoothctl devices Connected 2>/dev/null | head -n1)
  if [ -n "$bt_con" ]; then
    bt_ico="󰂯"
    vol_ico="󰋋"
  else
    bt_ico=""
    vol_ico="󰕾"
  fi

  vol_raw=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || echo "Volume: 0.0")
  if [[ "$vol_raw" =~ \[MUTED\] ]]; then
    vol_ico="󰝟"
  fi
  vol_pct=$(awk '{print int($2 * 100)}' <<< "$vol_raw")

  mic_raw=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)
  if [[ "$mic_raw" =~ \[MUTED\] ]]; then
    mic_ico=""
  fi

  local res=""
  if [ -n "$bt_ico" ]; then
    res="$bt_ico $vol_pct% $vol_ico"
  else
    res="$vol_pct% $vol_ico"
  fi

  if [ -n "$mic_ico" ]; then
    res="$res  $mic_ico"
  fi

  printf "%s" "$res"
}

get_notifications() {
  command -v swaync-client >/dev/null 2>&1 || return
  local dnd
  dnd=$(timeout 0.2s swaync-client -sw -D 2>/dev/null)
  if [ "$dnd" = "true" ]; then
    printf "󰂛"
    return
  fi
  local count
  count=$(timeout 0.2s swaync-client -sw -c 2>/dev/null)
  if [ -n "$count" ] && [ "$count" -gt 0 ]; then
    printf "%s 󰂚" "$count"
  else
    printf "󰂚"
  fi
}

get_network() {
  local eth wl ssid state carrier

  # 1. Check ethernet (carrier == 1)
  for eth in /sys/class/net/en* /sys/class/net/eth*; do
    if [ -f "$eth/carrier" ]; then
      read -r carrier < "$eth/carrier" 2>/dev/null || carrier=0
      if [ "$carrier" = "1" ]; then
        printf "󰈀 Ethernet"
        return
      fi
    fi
  done

  # 2. Check wireless interface
  for wl in /sys/class/net/wl*; do
    [ -d "$wl" ] || continue
    state=""
    [ -f "$wl/operstate" ] && read -r state < "$wl/operstate" 2>/dev/null
    if [ "$state" = "up" ]; then
      local ifname="${wl##*/}"
      ssid=$(iw dev "$ifname" link 2>/dev/null | sed -n 's/^[[:space:]]*SSID:[[:space:]]*//p')
      if [ -z "$ssid" ]; then
        ssid=$(nmcli -t -f TYPE,STATE,CONNECTION device 2>/dev/null | awk -F: '$1=="wifi" && $2=="connected" {print $3; exit}')
      fi
      if [ -n "$ssid" ]; then
        printf "󰤨 %s" "$ssid"
        return
      fi
    fi
  done

  # 3. Disconnected
  printf "󰤭 Disconnected"
}

update_status() {
  local parts=()
  local notif net audio_bt bat bright temp mem time_str

  notif=$(get_notifications)
  [ -n "$notif" ] && parts+=("$notif")

  net=$(get_network)
  [ -n "$net" ] && parts+=("$net")

  audio_bt=$(get_audio_and_bt)
  [ -n "$audio_bt" ] && parts+=("$audio_bt")

  temp=$(get_temp)
  [ -n "$temp" ] && parts+=("$temp")

  mem=$(get_memory)
  [ -n "$mem" ] && parts+=("$mem")

  bright=$(get_brightness)
  [ -n "$bright" ] && parts+=("$bright")

  bat=$(get_battery)
  [ -n "$bat" ] && parts+=("$bat")

  local status_line=""
  for part in "${parts[@]}"; do
    if [ -z "$status_line" ]; then
      status_line="$part"
    else
      status_line="$status_line  |  $part"
    fi
  done

  if [ "$1" = "--print" ]; then
    echo "$status_line"
    return
  fi

  somebar -c status "$status_line" 2>/dev/null || true
}

if [ "$1" = "--print" ]; then
  update_status --print
  exit 0
fi

trap 'update_status' USR1

# Run update loop
while true; do
  update_status
  sleep 1 &
  wait $! 2>/dev/null || true
done
