#!/usr/bin/env bash
# Lantern clock, audio visualizer, window animations, matching lock screen.
# Keeps: the Torii wallpaper, the Dusk theme, the top bar, the launcher and every shortcut.
# Set up:  bash ~/rice-dotfiles/dusk-live/desk.sh
# Undo:    bash ~/rice-dotfiles/dusk-live/desk.sh undo
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; LOG="$HERE/desk-log.txt"
C="$HOME/.config"; P="$HOME/.local/share/plasma/plasmoids"; ST="$HOME/.local/state/dusk-desk"
RC=plasma-org.kde.plasma.desktop-appletsrc; AV=luisbocanegra.audio.visualizer; CK=rice.lantern.clock
VID="$HOME/.local/share/wallpapers/snowlit-torii-gate.mp4"; LOCK="$HOME/.local/share/wallpapers/snowlit-torii-gate.png"
log() { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31mXX %s\033[0m\n' "$*"; exit 1; }
kwin() { busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true; }
undo() {
  [ -e "$ST/saved" ] || { echo "Nothing to undo."; return 1; }
  systemctl --user stop plasma-plasmashell.service
  for f in $RC kwinrc kscreenlockerrc; do if [ -e "$ST/$f" ]; then cp -a "$ST/$f" "$C/$f"; fi; done
  rm -rf "${P:?}/$AV" "${P:?}/$CK"; rm -f "$LOCK" "$ST/saved"
  systemctl --user start plasma-plasmashell.service; kwin
}
[ "$(id -u)" -ne 0 ] || die "Run this without sudo."
if [ "${1:-}" = undo ]; then undo && echo "Back to how it was. The Torii wallpaper stays."; exit; fi
command -v kwriteconfig6 >/dev/null || die "kwriteconfig6 not found. Nothing was changed."

log "1/4 Packages (official Fedora)"
need=()
for p in cava python3-websockets qt6-qtwebsockets-devel libksysguard; do rpm -q "$p" >/dev/null 2>&1 || need+=("$p"); done
if [ ${#need[@]} -gt 0 ]; then sudo dnf install -y --skip-unavailable "${need[@]}" || die "Package install failed. Nothing was changed."; else echo "All present."; fi

log "2/4 Saving your current setup and copying files"
mkdir -p "$ST" "$P"
if [ ! -e "$ST/saved" ]; then
  for f in $RC kwinrc kscreenlockerrc; do if [ -e "$C/$f" ]; then cp -aL "$C/$f" "$ST/$f" || die "Couldn't save $f. Nothing was changed."; fi; done
  touch "$ST/saved"
fi
rm -rf "${P:?}/$AV" "${P:?}/$CK"
cp -r "$HERE/plugins/$AV" "$HERE/$CK" "$P/" || { undo; die "Copy failed, put back."; }
chmod u+x "$P/$AV/contents/ui/tools/commandMonitor"

log "3/4 Window animations and lock screen"
K() { kwriteconfig6 --file kwinrc --group "$1" --key "$2" "$3"; }
K Plugins wobblywindowsEnabled true
K Effect-wobblywindows WobblynessLevel 1
K Plugins kwin4_effect_scaleEnabled false
K Plugins glideEnabled true
kwin
if [ -s "$VID" ] && ffmpeg -nostdin -v error -y -ss 2 -i "$VID" -frames:v 1 "$LOCK"; then
  kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://$LOCK"
else echo "Lock screen left as it was (couldn't read the wallpaper video)."; fi

log "4/4 Clock and visualizer (the desktop blinks once)"
T0="$(date '+%F %T')"
systemctl --user restart plasma-plasmashell.service; sleep 8
R="$(busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$(cat "$HERE/desk.js")" 2>&1)"; echo "$R"
P0="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"; sleep 12
P1="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"
{ echo "result: $R"; echo "pid: $P0 -> $P1"
  journalctl --user -u plasma-plasmashell --since "$T0" --no-pager -o cat | grep -iE 'lantern|visualizer|cava|sensor|error' | tail -40; } > "$LOG" 2>&1
if [ "$P0" != "$P1" ] || [ "${P1:-0}" = 0 ] || ! grep -q clock:ok <<<"$R"; then undo; die "Plasma didn't accept it, so everything is back as it was. Tell Claude: check the log."; fi
log "Done. Play a song and minimise your windows."
