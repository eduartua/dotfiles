# dotfiles

Arch Linux desktop (terminator1): [Mango](https://github.com/mangowm/mango)
(mangowm 0.19) with [DMS / Dux Shell](https://duxlabs.dev/docs/) for the bar,
dock, launcher, notifications, lock screen, clipboard and wallpaper.
Configs are linked into `$HOME` with GNU Stow.

## Layout

Each top-level folder is a stow package that mirrors the path from `$HOME`:

| Package | Links to | Notes |
|---|---|---|
| `mango/` | `~/.config/mango/*.conf` | `config.conf` sources `rules.conf`, `autostart.conf`, the DMS files and `binds.conf` |
| `dms/` | `~/.config/dms/` (whole folder) | only `settings.json` is tracked |
| `foot/` | `~/.config/foot/foot.ini` | colors come from DMS; Ctrl+Shift+o opens a visible URL, Ctrl+Shift+y copies one |
| `bash/` | `~/.bashrc`, `~/.bash_profile`, `~/.bash_aliases` | `.bash_profile` starts Mango on tty1; fzf gives Ctrl+R history, Ctrl+T files, Alt+C cd; git aliases use Oh My Zsh's names, plus `k`, `ktx`, `kns` |
| `readline/` | `~/.inputrc` | Up/Down search history for commands starting with what's typed |
| `starship/` | `~/.config/starship.toml` | prompt: starship's Tokyo Night preset |
| `fontconfig/` | `~/.config/fontconfig/fonts.conf` | |

Not stowed:

- `packages/`: `pacman.txt` and `aur.txt`, used by `install.sh`.
- `system/`: files for `/etc` (see [System files](#system-files)).
- `suckless/`: old dwm and st configs, kept for reference.

### Not in git

- `~/.config/mango/local.conf`: machine-specific or secret Mango settings,
  loaded last. Start from `local.conf.example`.
- `~/.bashrc.local`: machine-specific shell settings and tokens.
- `~/.config/mango/dms/`: written by DMS (`dms setup <part>`). Not loaded:
  `outputs.conf` (monitors are in `rules.conf`) and `input.conf` (keyboard
  is in `config.conf`).
- Everything DMS generates in `~/.config/dms/` other than `settings.json`.

### Installed by hand

Not in `packages/`, so `install.sh` does not install them. Use each tool's
own installer; `.bashrc` already puts `~/.local/bin` on `PATH` and loads
gcloud if it is there.

- Claude Code: `~/.local/bin/claude`.
- Antigravity CLI: `~/.local/bin/agy`.
- AWS CLI v2: `~/.local/share/aws-cli/`, linked as `~/.local/bin/aws`.
- Google Cloud SDK: `~/google-cloud-sdk/`.

## Restore on a fresh install

1. Install Arch with a user, `git` and network.
2. Clone and run:
   ```sh
   git clone git@github.com:eduartua/dotfiles.git ~/code/eduar/dotfiles
   cd ~/code/eduar/dotfiles
   ./install.sh
   ```
   It installs `packages/*.txt` (and `yay` if missing), moves any file a link
   would replace to `~/.config-backup-<date>_<time>/`, stows every package,
   sets up DMS and checks the Mango config.
3. Copy the [system files](#system-files) you need.
4. Enable Bluetooth (DMS manages it from the bar): `sudo systemctl enable --now bluetooth`.
5. Log out and log in on tty1. Mango starts, and DMS starts with it.

To relink configs only (no package installs): `./install.sh --stow-only`.
To link one package by hand: `stow --no-folding -t ~ foot`.

## Changing configs

Edit files in the repo; `~` only holds links to them.

- **Mango:** check with `mango -c ~/.config/mango/config.conf -p` (no output
  means OK), then press Super+Shift+r. Look up options in
  `/etc/mango/config.conf`, the installed default. Mango 0.18+ only accepts
  snake_case names (`monitor_rule`, `exec_once`); older names fail with
  "Unknown keyword".
- **Monitors:** `monitor_rule` lines in `mango/.config/mango/rules.conf`
  (Samsung left, Dell right, both scale 2). Get names with `wlr-randr`.
  Super+Shift+r applies changes; no relogin needed.
- **DMS:** change settings in the DMS settings window; `settings.json` in the
  repo updates by itself, so commit it afterwards. Border size, gaps and
  colors for Mango also come from DMS.

## Keybindings

Super is the main modifier (on this Keychron K2: the key labeled "option").
Ctrl and Alt are left free for apps, except Ctrl+Left/Right.

| Keys | Action |
|---|---|
| Super+Return | Terminal (foot) |
| Super+d | App launcher (rofi) |
| Super+Space | DMS launcher (apps, files, calculator) |
| Super+v | Clipboard history |
| Super+n | Notifications |
| Super+Escape | Lock screen |
| Print, Super+Shift+s | Screenshot of an area to the clipboard |
| Volume keys | Volume up / down / mute |
| Super+q | Close window |
| Super+j / Super+k | Focus next / previous window |
| Super+h / Super+l | Shrink / grow the master area |
| Super+i / Super+Shift+i | More / fewer windows in the master area |
| Super+Shift+Return | Swap focused window with the master |
| Super+f | Fullscreen |
| Super+Shift+Space | Toggle floating |
| Super+t / Super+m | Tile / monocle layout |
| Super+Shift+n | Next layout |
| Super+Tab | Overview of all tags |
| Super+1–9 | View tag |
| Super+Shift+1–9 | Move window to tag and follow it |
| Super+Ctrl+1–9 | Also show that tag's windows |
| Super+Left / Super+Right | Previous / next tag |
| Ctrl+Left / Ctrl+Right | Previous / next tag that has windows |
| Super+Ctrl+Left / Super+Ctrl+Right | Move window to previous / next tag |
| Super+, / Super+. | Focus monitor left / right |
| Super+Shift+, / Super+Shift+. | Move window to monitor left / right |
| Super+Shift+r | Reload Mango config |
| Super+Shift+e | Quit Mango |
| Super+left drag / Super+right drag | Move / resize window |
| Super+scroll | Previous / next tag with windows |

## System files

`system/` mirrors `/`. These are not linked; copy them as root:

```sh
# Wi-Fi (network blocks with passwords are added on the machine, never committed)
sudo install -m 600 system/etc/wpa_supplicant/wpa_supplicant-wlp2s0.conf /etc/wpa_supplicant/
# Security keys (YubiKey etc.) usable without root
sudo install -m 644 system/etc/udev/rules.d/70-u2f.rules /etc/udev/rules.d/
sudo udevadm control --reload
```
