#!/usr/bin/env bash
# Set up this machine from the repo: install packages, link configs with stow.
# Safe to run again.
#
#   ./install.sh               install packages, then link configs
#   ./install.sh --stow-only   only link configs (no sudo)
#
# Existing files that a link would replace are moved to
# ~/.config-backup-<date>_<time>/ first, never deleted.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.config-backup-$(date +%F_%H%M%S)"
cd "$DOTFILES"

# Linked file by file (--no-folding): the folders in ~/.config stay real, so
# files other programs generate there (e.g. ~/.config/mango/dms/) stay out
# of the repo.
FILE_PACKAGES=(bash fontconfig foot mango readline starship)
# DMS rewrites files in its folder, so ~/.config/dms is linked as one folder;
# a file link could be replaced by a plain file when DMS saves.
DIR_PACKAGES=(dms)

log() { printf '==> %s\n' "$*"; }

install_packages() {
  log "Installing pacman packages"
  sudo pacman -S --needed - < packages/pacman.txt

  if ! command -v yay >/dev/null; then
    log "Installing yay (AUR helper)"
    local tmp
    tmp="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay.git "$tmp/yay"
    (cd "$tmp/yay" && makepkg -si --noconfirm)
    rm -rf "$tmp"
  fi

  log "Installing AUR packages"
  # shellcheck disable=SC2046  # one package name per line
  yay -S --needed $(<packages/aur.txt)
}

# Move a real file or folder out of the way before stow links over it.
backup() {
  local target="$1" rel="${1#"$HOME"/}"
  if [[ -e $target && ! -L $target ]]; then
    mkdir -p "$BACKUP/$(dirname "$rel")"
    mv "$target" "$BACKUP/$rel"
    echo "    backed up ~/$rel"
  fi
}

link_configs() {
  command -v stow >/dev/null || { echo "stow is not installed: sudo pacman -S stow" >&2; exit 1; }

  log "Linking configs (backups go to $BACKUP)"
  local pkg f
  for pkg in "${FILE_PACKAGES[@]}"; do
    while IFS= read -r -d '' f; do
      backup "$HOME/${f#"$pkg"/}"
    done < <(find "$pkg" -type f -print0)
  done
  for pkg in "${DIR_PACKAGES[@]}"; do
    for f in "$pkg"/.config/*; do
      backup "$HOME/${f#"$pkg"/}"
    done
  done

  stow --no-folding -d "$DOTFILES" -t "$HOME" -R "${FILE_PACKAGES[@]}"
  stow -d "$DOTFILES" -t "$HOME" -R "${DIR_PACKAGES[@]}"

  # Put back the files DMS generated before (theme CSS, plugin state). -n: the
  # repo's settings.json wins over the backed-up one.
  if [[ -d $BACKUP/.config/dms ]]; then
    cp -an "$BACKUP/.config/dms/." "$HOME/.config/dms/"
  fi
}

setup_dms() {
  log "Setting up DMS"
  # foot includes this file and fails if it is missing; DMS fills it in.
  [[ -e ~/.config/foot/dank-colors.ini ]] || : > ~/.config/foot/dank-colors.ini

  # Fragments sourced by mango/config.conf. `dms setup <part>` only writes a
  # missing or empty file; outputs and input are left out on purpose.
  local part
  for part in colors layout cursor windowrules; do
    [[ -e ~/.config/mango/dms/$part.conf ]] || DMS_PRIVESC=sudo dms setup "$part"
  done

  # Start DMS with every Mango session (systemd user service).
  dms systemd status 2>/dev/null | grep -q ': enabled' || dms systemd enable --compositor mango
  # Running DMS still has the old settings folder open.
  if systemctl --user -q is-active dms; then dms restart; fi
}

check_mango() {
  log "Checking Mango config"
  # mango -p exits 0 even on errors, so check its output instead.
  local out
  out="$(mango -c ~/.config/mango/config.conf -p 2>&1)"
  if [[ -n $out ]]; then
    printf '%s\n' "$out" >&2
    exit 1
  fi
  echo "    OK"
}

[[ ${1:-} == --stow-only ]] || install_packages
link_configs
setup_dms
check_mango

cat <<'EOF'

Done. Next steps:
  - Already in Mango: press Super+Shift+r to reload. Otherwise log in on tty1.
  - Files under system/ are not linked; see README for where they go.
EOF
