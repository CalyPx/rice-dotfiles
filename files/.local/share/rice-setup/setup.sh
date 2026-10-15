#!/usr/bin/env bash
# Dusk rice + dev setup (Fedora KDE Plasma 6). Safe to re-run. Backs up everything it replaces.
# Run:  bash ~/.local/share/rice-setup/setup.sh
set -u
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/files"
TS="$(date +%Y%m%d-%H%M%S)"
BK="$HOME/rice-backup-$TS"
log()  { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

[ -d "$SRC" ] || { echo "missing $SRC"; exit 1; }
sudo -v || exit 1

# put <src> <dst>: copy with backup. Breaks symlinks (e.g. into an old dotfiles repo) instead of writing through them.
put() {
  local s="$1" d="$2" par; par="$(dirname "$d")"
  case "$d" in "$HOME"/?*) ;; *) warn "refusing to write outside \$HOME: $d"; return 1 ;; esac
  if [ -L "$par" ]; then   # parent dir is a symlink into another repo: turn it into a real dir
    mkdir -p "$BK$par"; cp -aL "$par/." "$BK$par/" 2>/dev/null
    local tmp; tmp="$(mktemp -d)"; cp -aL "$par/." "$tmp/"; unlink "$par"; mv "$tmp" "$par"
  fi
  mkdir -p "$par"
  if [ -e "$d" ] || [ -L "$d" ]; then mkdir -p "$BK$par"; cp -aL "$d" "$BK$d" 2>/dev/null; rm -f -- "$d"; fi
  cp -r "$s" "$d"
}

KW=kwriteconfig6; have $KW || KW=kwriteconfig5

# ---------------------------------------------------------------- 1. packages
log "Packages"
sudo dnf install -y --skip-unavailable \
  kitty papirus-icon-theme jetbrains-mono-fonts-all \
  git gh curl wget unzip jq \
  gcc gcc-c++ make cmake \
  nodejs npm python3-pip python3-virtualenv python3-devel \
  fzf eza bat ripgrep fd-find zoxide btop fastfetch git-delta lazygit \
  cava cmatrix cbonsai \
  zsh zsh-autosuggestions zsh-syntax-highlighting \
  || warn "Some packages failed. Check the dnf output above."

# ---------------------------------------------------------------- 2. Nerd Font
if ! fc-list | grep -qi "JetBrainsMono Nerd"; then
  log "JetBrainsMono Nerd Font"
  t="$(mktemp -d)"
  if curl -fL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" -o "$t/f.tar.xz"; then
    mkdir -p "$HOME/.local/share/fonts/JetBrainsMonoNerd"
    tar -xf "$t/f.tar.xz" -C "$HOME/.local/share/fonts/JetBrainsMonoNerd" && fc-cache -f
  else warn "Nerd Font download failed (kitty still works, prompt icons may show as boxes)."; fi
  rm -rf "$t"
fi

# ---------------------------------------------------------------- 3. dev runtimes + git
log "Dev tooling"
have uv   || curl -LsSf https://astral.sh/uv/install.sh | sh || warn "uv install failed"
have pnpm || sudo npm install -g pnpm || warn "pnpm install failed"

git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global push.autoSetupRemote true
git config --global rebase.autoStash true
git config --global rerere.enabled true
git config --global core.editor "code --wait"
if have delta; then
  git config --global core.pager delta
  git config --global interactive.diffFilter "delta --color-only"
  git config --global delta.navigate true
  git config --global delta.line-numbers true
  git config --global merge.conflictStyle zdiff3
fi
if [ -z "$(git config --global user.name)" ];  then read -rp "git user.name: " n;  [ -n "$n" ] && git config --global user.name "$n"; fi
if [ -z "$(git config --global user.email)" ]; then read -rp "git user.email: " m; [ -n "$m" ] && git config --global user.email "$m"; fi

# ---------------------------------------------------------------- 4. VS Code + Dusk theme
if ! have code; then
  log "VS Code"
  sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
  printf '[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc\n' \
    | sudo tee /etc/yum.repos.d/vscode.repo >/dev/null
  sudo dnf install -y code || warn "VS Code install failed"
fi
if have code; then
  log "VS Code extensions + Dusk theme"
  for e in PKief.material-icon-theme esbenp.prettier-vscode dbaeumer.vscode-eslint dsznajder.es7-react-js-snippets \
           bradlc.vscode-tailwindcss formulahendry.auto-rename-tag christian-kohler.path-intellisense mikestead.dotenv \
           ms-python.python ms-python.vscode-pylance ms-python.debugpy charliermarsh.ruff ms-toolsai.jupyter \
           usernamehw.errorlens eamodio.gitlens ritwickdey.LiveServer yzhang.markdown-all-in-one; do
    code --install-extension "$e" --force >/dev/null 2>&1 && echo "  ok  $e" || warn "failed $e"
  done
  t="$(mktemp -d)"; cp -r "$SRC/dusk-theme/." "$t/"
  if (cd "$t" && npx --yes @vscode/vsce package --allow-missing-repository --skip-license -o dusk.vsix >/dev/null 2>&1) \
     && code --install-extension "$t/dusk.vsix" --force >/dev/null 2>&1; then echo "  ok  Dusk theme"
  else
    d="$HOME/.vscode/extensions/rohit.dusk-theme-0.1.0"; mkdir -p "$d"; cp -r "$SRC/dusk-theme/." "$d/"
    echo "  ok  Dusk theme (copied; restart VS Code)"
  fi
  rm -rf "$t"
  S="$HOME/.config/Code/User/settings.json"
  [ -f "$S" ] && sed -i 's/"workbench.colorTheme": *"[^"]*"/"workbench.colorTheme": "Dusk"/' "$S"
fi

# ---------------------------------------------------------------- 5. terminal, prompt, shell, eye-candy
log "Terminal"
bash "$(dirname "${BASH_SOURCE[0]}")/term.sh"
have zsh && [ "$(basename "${SHELL:-}")" != "zsh" ] && sudo usermod -s "$(command -v zsh)" "$USER"

# ---------------------------------------------------------------- 6. KDE look
log "Wallpaper, colours, fonts"
mkdir -p "$HOME/.local/share/wallpapers" "$HOME/.local/share/color-schemes"
cp "$SRC/wallpaper.png" "$HOME/.local/share/wallpapers/dusk.png"
cp "$SRC/Dusk.colors"   "$HOME/.local/share/color-schemes/Dusk.colors"
have plasma-apply-colorscheme && plasma-apply-colorscheme Dusk
have plasma-apply-wallpaperimage && plasma-apply-wallpaperimage "$HOME/.local/share/wallpapers/dusk.png"
have plasma-apply-icontheme && plasma-apply-icontheme Papirus-Dark
$KW --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://$HOME/.local/share/wallpapers/dusk.png"
$KW --file kdeglobals --group General --key fixed "JetBrainsMono Nerd Font,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"

# default terminal = kitty
KD="$(basename "$(ls /usr/share/applications/*kitty*.desktop 2>/dev/null | grep -v -- '-open' | head -1)" 2>/dev/null)"; KD="${KD:-kitty.desktop}"
$KW --file kdeglobals --group General --key TerminalApplication kitty
$KW --file kdeglobals --group General --key TerminalService "$KD"

# effects: no wobble, keep blur; 4 workspaces
$KW --file kwinrc --group Plugins --key wobblywindowsEnabled false
$KW --file kwinrc --group Plugins --key blurEnabled true
$KW --file kwinrc --group Desktops --key Number 4
$KW --file kwinrc --group Desktops --key Rows 1

# ---------------------------------------------------------------- 7. shortcuts
log "Shortcuts"
G="$HOME/.config/kglobalshortcutsrc"; cp -n "$G" "$G.pre-rice-backup" 2>/dev/null || true
ks()  { $KW --file kglobalshortcutsrc --group "$1" --key "$2" "$3"; }
svc() { $KW --file kglobalshortcutsrc --group services --group "$1" --key _launch "$2"; }
svc com.mitchellh.ghostty.desktop "none"
svc "$KD"                   "Meta+Return"
svc org.kde.dolphin.desktop "Meta+E"
svc code.desktop            "Meta+C"
svc ulauncher.desktop       "Meta+Space"
ks kwin "Window Maximize"          "Meta+Up,Meta+PgUp,Maximize Window"
ks kwin "Window Minimize"          "Meta+Down,Meta+PgDown,Minimize Window"
ks kwin "Window Quick Tile Top"    "none,Meta+Up,Quick Tile Window to the Top"
ks kwin "Window Quick Tile Bottom" "none,Meta+Down,Quick Tile Window to the Bottom"
ks kwin "Window Quick Tile Left"   "Meta+Left,Meta+Left,Quick Tile Window to the Left"
ks kwin "Window Quick Tile Right"  "Meta+Right,Meta+Right,Quick Tile Window to the Right"
for n in 1 2 3 4; do
  ks kwin "Switch to Desktop $n" "Meta+Ctrl+$n,Ctrl+F$n,Switch to Desktop $n"
  ks kwin "Window to Desktop $n" "Meta+Ctrl+Shift+$n,none,Window to Desktop $n"
done

# ---------------------------------------------------------------- 8. top bar, widgets, animations
log "Top bar, widgets, animations"
bash "$(dirname "${BASH_SOURCE[0]}")/ui.sh"

# ---------------------------------------------------------------- 9. login screen
log "Login screen"
if systemctl is-enabled sddm >/dev/null 2>&1; then
  th="$(grep -rhs '^Current=' /etc/sddm.conf /etc/sddm.conf.d /usr/lib/sddm/sddm.conf.d 2>/dev/null | tail -1 | cut -d= -f2)"; th="${th:-breeze}"
  if [ -d "/usr/share/sddm/themes/$th" ]; then
    sudo install -Dm644 "$SRC/wallpaper.png" "/usr/share/sddm/themes/$th/dusk.png"
    printf '[General]\ntype=image\nbackground=/usr/share/sddm/themes/%s/dusk.png\n' "$th" | sudo tee "/usr/share/sddm/themes/$th/theme.conf.user" >/dev/null
  else warn "SDDM theme '$th' not found. Set the login wallpaper in System Settings > Login Screen."; fi
else
  warn "Login manager is not SDDM. Set the login wallpaper in System Settings > Login Screen."
fi

# ---------------------------------------------------------------- 10. reload
systemctl --user restart plasma-kglobalaccel.service 2>/dev/null || warn "Could not hot-reload shortcuts."
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure 2>/dev/null || true

log "Done. Log out and back in once."
echo "Backups of replaced files: $BK"
cat <<'EOF'

Terminal:  Super+Return   ctrl+shift+enter = split right, ctrl+shift+minus = split down, alt+arrows = move between splits
           ctrl+shift+z   zoom a split          ctrl+shift+a then m/l = opacity up/down
Aliases:   ff (fastfetch)  viz (cava)  matrix (cmatrix)  bonsai (cbonsai)  lg (lazygit)  nd (npm run dev)  mkvenv
Desktop:   Super+E files, Super+C VS Code, Super+Space launcher, Super+Left/Right/Up/Down snap/max/min
           Super+Ctrl+1..4 workspace, Super+Ctrl+Shift+1..4 send window
EOF
