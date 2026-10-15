#!/usr/bin/env bash
# UI-only part of the rice: minimal auto-hide top bar, desktop widgets, animations, launcher key. Safe to re-run, no sudo.
# Run:  bash ~/.local/share/rice-setup/ui.sh
set -u
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/files"
log()  { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
KW=kwriteconfig6; have $KW || KW=kwriteconfig5

# ---------------------------------------------------------------- animations
log "Animations"
$KW --file kdeglobals --group KDE --key AnimationDurationFactor 0.8
P() { $KW --file kwinrc --group Plugins --key "$1" "$2"; }
P slideEnabled true
P magiclampEnabled true
P kwin4_effect_squashEnabled false
P kwin4_effect_scaleEnabled true
P kwin4_effect_fadeEnabled false
P kwin4_effect_maximizeEnabled true
P kwin4_effect_geometry_changeEnabled true
P slidingpopupsEnabled true
P fadingpopupsEnabled true
P blurEnabled true
P wobblywindowsEnabled false
P overviewEnabled true

# ---------------------------------------------------------------- shortcuts
log "Shortcuts: Super+L launcher, Super+Return kitty, Super+Q next workspace"
KS() { $KW --file kglobalshortcutsrc --group "$1" --key "$2" "$3"; }
KD="$(basename "$(ls /usr/share/applications/*kitty*.desktop 2>/dev/null | grep -v -- '-open' | head -1)" 2>/dev/null)"; KD="${KD:-kitty.desktop}"

# Launcher (KRunner ships with KDE): Super+L (also Alt+Space; Super+Space is the Nepali/English switch)
$KW --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop --key _launch "Meta+L	Alt+Space"
$KW --file kglobalshortcutsrc --group services --group ulauncher.desktop --key _launch "none"
# Lock screen moves to Super+Shift+L (Ctrl+Alt+L still works too)
KS ksmserver "Lock Session" "Screensaver	Meta+Shift+L,Screensaver	Meta+L,Lock Session"

# Terminal
$KW --file kglobalshortcutsrc --group services --group "$KD" --key _launch "Meta+Return"
$KW --file kglobalshortcutsrc --group services --group com.mitchellh.ghostty.desktop --key _launch "none"

# Workspaces: Super+Q = next (wraps 4 -> 1), Super+Shift+Q = previous
KS plasmashell "manage activities" "none,Meta+Q,Show Activity Switcher"
KS kwin "Switch to Next Desktop"     "Meta+Q,none,Switch to Next Desktop"
KS kwin "Switch to Previous Desktop" "Meta+Shift+Q,none,Switch to Previous Desktop"
$KW --file kwinrc --group Windows --key RollOverDesktops true

# ---------------------------------------------------------------- ghost-cursor fix
# Hardware-cursor glitches (cursor "shadows" while the GPU is busy) are common on Wayland with hybrid/NVIDIA laptops.
# Drawing the cursor in software avoids them.
log "Cursor glitch fix (takes effect after next login)"
mkdir -p "$HOME/.config/plasma-workspace/env"
printf '#!/bin/sh\nexport KWIN_FORCE_SW_CURSOR=1\n' > "$HOME/.config/plasma-workspace/env/rice-cursor.sh"
chmod +x "$HOME/.config/plasma-workspace/env/rice-cursor.sh"
# same variable via systemd user environment (belt and braces)
mkdir -p "$HOME/.config/environment.d"
printf 'KWIN_FORCE_SW_CURSOR=1\n' > "$HOME/.config/environment.d/90-rice-cursor.conf"
# The "busy" cursor that appears while an app launches changes shape repeatedly, which is what leaves ghost cursors. Turn it off.
$KW --file klaunchrc --group FeedbackStyle --key BusyCursor false
$KW --file klaunchrc --group BusyCursorSettings --key Bouncing false

# ---------------------------------------------------------------- Ctrl+1..4 = workspaces 1..4 (Super+Ctrl+1..4 still works too)
log "Ctrl+1..4 switch workspace"
for n in 1 2 3 4; do
  KS kwin "Switch to Desktop $n" "Ctrl+$n	Meta+Ctrl+$n,Ctrl+F$n,Switch to Desktop $n"
done

# ---------------------------------------------------------------- a little glass
log "Glass: slightly stronger blur"
$KW --file kwinrc --group Effect-blur --key BlurStrength 10
$KW --file kwinrc --group Effect-blur --key NoiseStrength 3

# ---------------------------------------------------------------- top bar + widgets
log "Top bar"
run_js() { busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$1" >/dev/null 2>&1 || warn "plasmashell script failed ($2)"; }
run_js "$(cat "$SRC/panel.js")" panel
run_js "$(cat "$SRC/desktop.js")" desktop

# ---------------------------------------------------------------- cheat sheet command: `keys`
cp "$SRC/cheatsheet.md" "$HOME/.local/share/rice-setup/cheatsheet.md" 2>/dev/null
Z="$HOME/.config/zsh/rice.zsh"
if [ -f "$Z" ] && ! grep -q "^alias keys=" "$Z"; then
  printf "\nalias keys='bat --paging=never -l md ~/.local/share/rice-setup/cheatsheet.md 2>/dev/null || cat ~/.local/share/rice-setup/cheatsheet.md'\n" >> "$Z"
fi

systemctl --user restart plasma-kglobalaccel.service 2>/dev/null || warn "Could not hot-reload shortcuts; log out and back in."
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true
log "Done. Log out and back in once so the launcher key and animations fully apply."
