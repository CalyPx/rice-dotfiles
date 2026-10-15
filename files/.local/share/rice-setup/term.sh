#!/usr/bin/env bash
# Terminal part of the rice: kitty, prompt, shell, git UI, btop, fastfetch, dropdown terminal. Safe to re-run, no sudo.
# Run:  bash ~/.local/share/rice-setup/term.sh
set -u
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/files"
HOME_RS="$HOME/.local/share/rice-setup"
TS="$(date +%Y%m%d-%H%M%S)"; BK="$HOME/rice-backup-$TS"
log()  { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
KW=kwriteconfig6; have $KW || KW=kwriteconfig5

put() { # copy with backup; breaks symlinks instead of writing through them
  local s="$1" d="$2" par; par="$(dirname "$d")"
  case "$d" in "$HOME"/?*) ;; *) warn "refusing to write outside \$HOME: $d"; return 1 ;; esac
  if [ -L "$par" ]; then
    mkdir -p "$BK$par"; cp -aL "$par/." "$BK$par/" 2>/dev/null
    local tmp; tmp="$(mktemp -d)"; cp -aL "$par/." "$tmp/"; unlink "$par"; mv "$tmp" "$par"
  fi
  mkdir -p "$par"
  if [ -e "$d" ] || [ -L "$d" ]; then mkdir -p "$BK$par"; cp -aL "$d" "$BK$d" 2>/dev/null; rm -f -- "$d"; fi
  cp -r "$s" "$d"
}

log "kitty, prompt, shell"
put "$SRC/kitty.conf"                 "$HOME/.config/kitty/kitty.conf"
put "$SRC/quick-access-terminal.conf" "$HOME/.config/kitty/quick-access-terminal.conf"
put "$SRC/starship.toml"              "$HOME/.config/starship.toml"
put "$SRC/rice.zsh"                   "$HOME/.config/zsh/rice.zsh"
grep -q "zsh/rice.zsh" "$HOME/.zshrc" 2>/dev/null || printf '\n# rice-setup\n[ -f ~/.config/zsh/rice.zsh ] && source ~/.config/zsh/rice.zsh\n' >> "$HOME/.zshrc"

log "fastfetch (image logo), cava, lazygit, btop"
mkdir -p "$HOME_RS"; cp "$SRC/logo.png" "$HOME_RS/logo.png"; cp "$SRC/cheatsheet.md" "$HOME_RS/cheatsheet.md" 2>/dev/null
put "$SRC/fastfetch.jsonc" "$HOME/.config/fastfetch/config.jsonc"
sed -i "s|~/.local/share/rice-setup/logo.png|$HOME_RS/logo.png|" "$HOME/.config/fastfetch/config.jsonc"
put "$SRC/cava.config"     "$HOME/.config/cava/config"
put "$SRC/lazygit.yml"     "$HOME/.config/lazygit/config.yml"
mkdir -p "$HOME/.config/btop/themes"; cp "$SRC/btop-dusk.theme" "$HOME/.config/btop/themes/dusk.theme"
if [ -f "$HOME/.config/btop/btop.conf" ]; then
  sed -i -e 's/^color_theme *=.*/color_theme = "dusk"/' -e 's/^theme_background *=.*/theme_background = False/' "$HOME/.config/btop/btop.conf"
fi

log "Dropdown terminal on F12"
mkdir -p "$HOME/.local/share/applications"
cp "$SRC/kitty-dropdown.desktop" "$HOME/.local/share/applications/kitty-dropdown.desktop"
have update-desktop-database && update-desktop-database "$HOME/.local/share/applications" 2>/dev/null
have kbuildsycoca6 && kbuildsycoca6 >/dev/null 2>&1
$KW --file kglobalshortcutsrc --group services --group kitty-dropdown.desktop --key _launch "F12"
kitten quick-access-terminal --help >/dev/null 2>&1 || warn "this kitty is too old for the dropdown terminal (needs 0.42+); F12 will do nothing."
systemctl --user restart plasma-kglobalaccel.service 2>/dev/null || warn "Log out and back in so F12 registers."

log "Done. Open a NEW kitty window (Super+Return) to see it. Then try: ff, p, lg, top, F12."
