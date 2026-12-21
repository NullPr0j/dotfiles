# TODO

## Add KDE Connect Screenshot-to-Clipboard & Notification Listener

Wire up a lightweight background listener in the `dwl` setup so files and screenshots sent from paired phones via KDE Connect:
1. Trigger a desktop notification via `notify-send` (displayed by `swaync`, since KDE Connect's `kdeconnect.notifyrc` lacks a file-received popup outside Plasma's `kuiserver`).
2. Automatically copy received images (`.png`, `.jpg`, `.jpeg`, `.webp`) to the Wayland clipboard via `wl-copy` (which will also flow into `cliphist-image` in `~/.config/dwl/autostart.sh`).

### Implementation notes
- Add a helper script (e.g., `~/.config/dwl/scripts/kdeconnect-share-watch.sh` or `~/.local/bin/kdeconnect-share-watch`) that listens on session D-Bus:
  ```bash
  dbus-monitor --session "type='signal',interface='org.kde.kdeconnect.device.share',member='shareReceived'" |
  python3 -u -c '
  import os, re, subprocess, sys, urllib.parse
  armed = False
  mimes = {".png": "image/png", ".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".webp": "image/webp"}
  for line in sys.stdin:
      if "member=shareReceived" in line:
          armed = True
          continue
      if armed:
          armed = False
          m = re.search(r"string \"file://(.*)\"$", line.strip())
          if not m:
              continue
          path = urllib.parse.unquote(m.group(1))
          if not os.path.isfile(path):
              continue
          name = os.path.basename(path)
          ext = os.path.splitext(path)[1].lower()
          if ext in mimes:
              with open(path, "rb") as f:
                  subprocess.run(["wl-copy", "-t", mimes[ext]], stdin=f)
              subprocess.run(["notify-send", "KDE Connect", f"Copied to clipboard: {name}"])
          else:
              subprocess.run(["notify-send", "KDE Connect", f"Received: {name}"])
  '
  ```
- Launch it from `~/.config/dwl/autostart.sh` using the existing `uwsm_app` helper (guarding against duplicate instances if `autostart.sh` re-runs, and ensuring `kdeconnectd` is started/restarted if not already running).
- Optionally configure KDE Connect's save directory (`incoming_path` in `~/.config/kdeconnect/<device_id>/kdeconnect_share/config` under `[General]`, e.g., `~/Pictures/Phone` or `~/Downloads/%1`) and verify `pkill` / `uwsm` cleanup on session exit.
