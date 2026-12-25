#!/usr/bin/env bash
# Smooth 82.5 fps wallpaper video and a clean start after login. Look, theme and shortcuts don't change.
# Set up:  bash ~/rice-dotfiles/dusk-live/smooth.sh
# Undo:    bash ~/rice-dotfiles/dusk-live/smooth.sh undo
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; LOG="$HERE/smooth-log.txt"
S="$HOME/.local/share"; C="$HOME/.config"; RC=plasma-org.kde.plasma.desktop-appletsrc; ID=rice.torii.live; PD="$S/plasma/wallpapers"; ST="$HOME/.local/state/dusk-smooth"
V="$S/wallpapers/snowlit-torii-gate-smooth.mp4"; F="$HERE/$ID/contents/ui/overlay/first.jpg"; SP="$S/plasma/look-and-feel/rice.torii.splash/contents/splash/scene.jpg"
die() { printf '\033[1;31mXX %s\033[0m\n' "$*"; exit 1; }
undo() {
  [ -e "$ST/saved" ] || { echo "Nothing to undo."; return 1; }
  systemctl --user stop plasma-plasmashell.service
  cp -a "$ST/$RC" "$C/$RC"; rm -rf "${PD:?}/$ID"; cp -r "$ST/$ID" "$PD/"; if [ -e "$ST/splash.jpg" ]; then cp "$ST/splash.jpg" "$SP"; fi
  systemctl --user start plasma-plasmashell.service; rm -rf "$ST"
}
[ "$(id -u)" -ne 0 ] || die "Run this without sudo."
if [ "${1:-}" = undo ]; then undo && echo "Back to how it was."; exit; fi
[ -s "$V" ] && [ -s "$F" ] && ffmpeg -nostdin -v error -i "$V" -frames:v 30 -f null - || die "The smooth video is missing or doesn't play. Nothing was changed."
grep -q "^wallpaperplugin=$ID" "$C/$RC" || die "The Torii wallpaper isn't active. Nothing was changed."
if [ ! -e "$ST/saved" ]; then
  mkdir -p "$ST" && cp -aL "$C/$RC" "$ST/" && cp -r "$PD/$ID" "$ST/" || die "Couldn't save your setup. Nothing was changed."
  if [ -e "$SP" ]; then cp "$SP" "$ST/splash.jpg"; fi; touch "$ST/saved"
fi
echo "Setting it (the desktop blinks once, about 20 seconds)..."
T0="$(date '+%F %T')"
systemctl --user stop plasma-plasmashell.service
rm -rf "${PD:?}/$ID"; cp -r "$HERE/$ID" "$PD/"; chmod u+x "$PD/$ID/contents/ui/overlay/commandMonitor" "$PD/$ID/contents/ui/tools/gdbus_get_signal.sh"
python3 "$HERE/settle.py" "$C/$RC" "file://$V"; ok=$?
if [ -e "$SP" ]; then cp "$F" "$SP"; fi
systemctl --user start plasma-plasmashell.service; sleep 6
a="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"; sleep 12; b="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"
{ echo "pid: $a -> $b, config: $ok"; echo "cpu of plasmashell: $(ps -o %cpu= -p "$b")"
  journalctl --user -u plasma-plasmashell --since "$T0" --no-pager -o cat | grep -iE 'torii|Stream #|qml|error' | tail -30; } > "$LOG" 2>&1
if [ "$a" != "$b" ] || [ "${b:-0}" = 0 ] || [ $ok -ne 0 ]; then undo; die "Something went wrong, so everything is back as it was. Tell Claude: check the log."; fi
if [ -d "$S/icons/Bibata-Modern-Ice" ]; then kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme Bibata-Modern-Ice; fi
echo "Done. Minimise your windows and watch the snow. Then log out and in once to see the clean start."
