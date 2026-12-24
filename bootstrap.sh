#!/usr/bin/env bash
# One-click bootstrap script for NullPr0j/dotfiles (branch: suckless++)
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/NullPr0j/dotfiles/suckless%2B%2B/bootstrap.sh | bash
set -euo pipefail

REPO_URL="https://github.com/NullPr0j/dotfiles.git"
BRANCH="suckless++"
DOTFILES_DIR="$HOME/.dotfiles"
BACKUP_DIR="$HOME/.dotfiles-backup"

log() { printf '\n==> %s\n' "$1"; }

dotgit() {
  git --git-dir="$DOTFILES_DIR" --work-tree="$HOME" "$@"
}

# 1. Ensure git & base-devel are available
if ! command -v git >/dev/null 2>&1; then
  log "Installing git..."
  sudo pacman -S --needed --noconfirm git
fi

# 2. Clone & checkout bare dotfiles repo (suckless++ branch)
if [ ! -d "$DOTFILES_DIR" ]; then
  log "Cloning $REPO_URL (branch: $BRANCH) into $DOTFILES_DIR..."
  git clone --bare --branch "$BRANCH" "$REPO_URL" "$DOTFILES_DIR"
  dotgit config --local status.showUntrackedFiles no

  if ! dotgit checkout "$BRANCH" 2>/dev/null; then
    log "Backing up conflicting files to $BACKUP_DIR..."
    mkdir -p "$BACKUP_DIR"
    dotgit checkout "$BRANCH" 2>&1 | grep -E "^\s+" | awk '{print $1}' | while read -r f; do
      [ -e "$HOME/$f" ] || continue
      mkdir -p "$BACKUP_DIR/$(dirname "$f")"
      mv "$HOME/$f" "$BACKUP_DIR/$f"
    done
    dotgit checkout "$BRANCH"
  fi
else
  log "Using existing $DOTFILES_DIR (branch: $(dotgit rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown))."
fi

# 3. Install official Arch packages
if [ -f "$HOME/packages.txt" ]; then
  log "Installing official Arch packages..."
  mapfile -t PKGS < <(grep -vE '^\s*(#|$)' "$HOME/packages.txt")
  sudo pacman -S --needed --noconfirm "${PKGS[@]}"

  mapfile -t AUR_PKGS < <(sed -n 's/^# AUR:\s*//p' "$HOME/packages.txt")
  if [ "${#AUR_PKGS[@]}" -gt 0 ]; then
    AUR_HELPER=""
    if command -v paru >/dev/null 2>&1; then
      AUR_HELPER="paru"
    elif command -v yay >/dev/null 2>&1; then
      AUR_HELPER="yay"
    else
      log "Installing yay-bin for AUR packages (${AUR_PKGS[*]})..."
      TMP_YAY="$(mktemp -d)"
      git clone https://aur.archlinux.org/yay-bin.git "$TMP_YAY/yay-bin"
      (cd "$TMP_YAY/yay-bin" && makepkg -si --noconfirm)
      rm -rf "$TMP_YAY"
      AUR_HELPER="yay"
    fi
    log "Installing AUR packages via $AUR_HELPER: ${AUR_PKGS[*]}..."
    "$AUR_HELPER" -S --needed --noconfirm "${AUR_PKGS[@]}"
  fi
fi

# 4. Build and install dwl & somebar into ~/.local/bin
mkdir -p "$HOME/.local/bin"

if [ -d "$HOME/suckless/dwl" ]; then
  log "Building and installing dwl..."
  make -C "$HOME/suckless/dwl" clean
  make -C "$HOME/suckless/dwl" -j"$(nproc)"
  install -m 755 "$HOME/suckless/dwl/dwl" "$HOME/.local/bin/dwl"
fi

if [ -d "$HOME/suckless/somebar" ]; then
  log "Building and installing somebar..."
  rm -rf "$HOME/suckless/somebar/build"
  meson setup "$HOME/suckless/somebar/build" "$HOME/suckless/somebar"
  ninja -C "$HOME/suckless/somebar/build"
  install -m 755 "$HOME/suckless/somebar/build/somebar" "$HOME/.local/bin/somebar"
fi

# 5. Permissions, wallpaper symlink, and user services
log "Setting executable permissions and enabling user services..."
chmod +x "$HOME/.config/dwl/autostart.sh" "$HOME/.config/dwl/scripts/"* 2>/dev/null || true
for s in dwl-terminal dwl-menu dwl-context-menu startdwl notreboot cleaner yazi-mtp; do
  [ -f "$HOME/.local/bin/$s" ] && chmod +x "$HOME/.local/bin/$s"
done

if [ -d "$HOME/Pictures/wallpapers" ] && [ ! -e "$HOME/Pictures/wallpapers/wallpaper.jpg" ]; then
  [ -f "$HOME/Pictures/wallpapers/gruvbox_astro.jpg" ] && \
    ln -sf "$HOME/Pictures/wallpapers/gruvbox_astro.jpg" "$HOME/Pictures/wallpapers/wallpaper.jpg"
fi

systemctl --user daemon-reload 2>/dev/null || true
systemctl --user enable foot-server.service swaync.service 2>/dev/null || true

log "Done! Start dwl from a TTY with: startdwl"
