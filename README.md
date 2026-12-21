# Dotfiles (`suckless++`)

A minimal, Gruvbox-themed **Suckless Wayland** desktop built around a custom-patched **`dwl`** compositor and **`somebar`**, managed via a bare Git repository (`~/.dotfiles`) with one-click Arch Linux bootstrapping.

---

## Current Desktop Stack

| Component | Tool / Path | Notes |
| --- | --- | --- |
| **Compositor** | [`dwl`](suckless/dwl) (`wlroots-0.20`) | Custom-patched C source in `~/suckless/dwl` |
| **Status Bar** | [`somebar`](suckless/somebar) | Gruvbox Dark palette, fed by `~/.config/dwl/scripts/status.sh` |
| **Terminal** | `foot` (`foot --server` + `footclient`), `kitty` | Launched via `~/.local/bin/dwl-terminal` |
| **Launcher & Menus** | `fuzzel` | App menu (`dwl-menu`), emoji picker, cliphist, powermenu, wallpaper switcher |
| **Notifications** | `swaync` | Gruvbox styling, toggled with `Alt + X` |
| **Lock & Idle** | `hyprlock` + `hypridle` | 30m lock, 90m suspend, lock before sleep (`~/.config/hypr/`) |
| **Wallpaper** | `wbg` | Wallpapers in `~/Pictures/wallpapers/` |
| **Clipboard** | `wl-clipboard` + `cliphist` | Text & image history |
| **Screenshots** | `grim` + `slurp` + `swappy` | Fullscreen, region, monitor, open-latest |
| **Audio / BT / Net** | `wiremix`, `bluetuith`, `nmtui` | TUI popups in floating `foot` |

---

## Keybindings (Quick Reference)

* **Terminals & Launcher**: `Mod + Return` (`foot`), `Mod + Shift + Return` (`kitty`), `Mod + D` (`fuzzel`)
* **TUI Controls**: `Mod + Shift + M` (`wiremix`), `Mod + Shift + B` (`bluetuith`), `Mod + Shift + N` (`nmtui`)
* **Window Management**: `Mod + Q` (close), `Mod + J/K` (focus stack), `Mod + H/L` (master size), `Mod + T/M` (tile/monocle), `Mod + Space` (switch focus between floating and tiled), `Mod + Shift + Space` (toggle floating), `Mod + Shift + F` / `F11` (fullscreen)
* **Utilities**: `Mod + E` (emoji), `Mod + V` (clipboard), `Mod + W` (wallpaper), `Mod + Shift + X` (powermenu), `Alt + X` (notifications)
* **Tags**: `Mod + 1..0` (normal tags 1–10), `Mod + ,/.` (cycle tags), `Mod + ~` (view all), `Mod + - / A / R / S` (special/scratchpad tags)

---

## How It Was Made

1. **Migration from Sway / Hyprland to Suckless Wayland**:
   * Replaced Hyprland, Waybar, and Rofi with `dwl`, `somebar`, `fuzzel`, `wbg`, and `foot` (server/client mode), keeping only `hypridle` and `hyprlock` for session idle/locking and stripping unused IMEs/configs.
2. **Direct C/C++ Compositor & Bar Patches** (no external IPC daemons or wrapper bloat):
   * **Browser & Popup Rules (`dwl.c` / `config.h`)**: First instance of a browser (`zen`, `brave-origin`, `brave-browser`, `firefox`, etc.) tiles; any secondary window of that browser auto-floats via an in-memory `clients` check; Chrome/Brave extension popups (`crx_*`, e.g., Bitwarden) always float.
   * **Stacking & Focus Fixes (`dwl.c`)**: Focused/newly mapped windows raise above floating windows, fullscreen unset race and XDG/XWayland activation are fixed, tiled windows cannot be dragged with `Mod + Mouse`, workspace-wide floating layout (`><>`) is removed, and `Mod + Space` jumps between floating and tiled focus.
   * **Input & Stability Fixes (`dwl.c`, `somebar`)**: Independent touchpad vs. mouse natural scrolling (`natural_scrolling` vs. `mouse_natural_scrolling`), XWayland null-monitor lid-close crash fix, and `somebar` `wl_output` v4 + status-cache fixes.
3. **Single-Repo Structure**:
   * Everything (`~/suckless/`, `~/.config/`, `~/.local/bin/` scripts, `~/Pictures/wallpapers/`, `packages.txt`, and `bootstrap.sh`) is tracked together on the `suckless++` branch of `~/.dotfiles` (excluding compiled binaries and build artifacts).

---

## One-Click Bootstrap (Arch Linux)

```bash
curl -fsSL https://raw.githubusercontent.com/NullPr0j/dotfiles/suckless%2B%2B/bootstrap.sh | bash
```

`bootstrap.sh` clones the bare repo into `~/.dotfiles`, backs up conflicting files to `~/.dotfiles-backup`, installs packages from `packages.txt` (plus `bluetuith` and `wbg` from AUR), compiles and installs `dwl` and `somebar` into `~/.local/bin/`, and enables `foot-server` and `swaync` user services. Start the desktop from a TTY with `startdwl`.
