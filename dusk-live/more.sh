#!/usr/bin/env bash
# Song name, commit week and softer motion on the wallpaper, Papirus icons with indigo folders, Torii login splash.
# Keeps the Dusk colours, video, top bar, launcher and shortcuts.
# Set up:  bash ~/rice-dotfiles/dusk-live/more.sh
# Undo:    bash ~/rice-dotfiles/dusk-live/more.sh undo
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; LOG="$HERE/more-log.txt"
S="$HOME/.local/share"; PD="$S/plasma/wallpapers"; ID=rice.torii.live; ST="$HOME/.local/state/dusk-more"
LF="$S/plasma/look-and-feel/rice.torii.splash"; IC="$S/icons/Torii"; RC="$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
die() { printf '\033[1;31mXX %s\033[0m\n' "$*"; exit 1; }
icons() {  # $1 = theme name
  local t; for t in /usr/libexec/plasma-changeicons /usr/lib64/libexec/plasma-changeicons; do [ -x "$t" ] && { "$t" "$1" >/dev/null 2>&1 && return; }; done
  kwriteconfig6 --file kdeglobals --group Icons --key Theme "$1"
}
undo() {
  [ -e "$ST/saved" ] || { echo "Nothing to undo."; return 1; }
  icons "$(cat "$ST/icons")"
  [ -s "$ST/icons-set" ] || kwriteconfig6 --file kdeglobals --group Icons --key Theme --delete
  if [ -s "$ST/splash" ]; then kwriteconfig6 --file ksplashrc --group KSplash --key Theme "$(cat "$ST/splash")"; else kwriteconfig6 --file ksplashrc --group KSplash --key Theme --delete; fi
  systemctl --user stop plasma-plasmashell.service
  rm -rf "${PD:?}/$ID"; cp -r "$ST/$ID" "$PD/"
  systemctl --user start plasma-plasmashell.service
  rm -rf "$LF" "$IC" "$ST"
}
[ "$(id -u)" -ne 0 ] || die "Run this without sudo."
if [ "${1:-}" = undo ]; then undo && echo "Back to how it was before."; exit; fi
grep -q "^wallpaperplugin=$ID" "$RC" && [ -d "$PD/$ID" ] || die "Run scene.sh first. Nothing was changed."
[ -d /usr/share/icons/Papirus-Dark ] || sudo dnf install -y papirus-icon-theme || die "Couldn't install Papirus. Nothing was changed."

if [ ! -e "$ST/saved" ]; then
  mkdir -p "$ST" && cp -r "$PD/$ID" "$ST/" || die "Couldn't save the current version. Nothing was changed."
  kreadconfig6 --file kdeglobals --group Icons --key Theme > "$ST/icons-set"
  grep -q . "$ST/icons-set" && cp "$ST/icons-set" "$ST/icons" || { : > "$ST/icons-set"; echo breeze-dark > "$ST/icons"; }
  kreadconfig6 --file ksplashrc --group KSplash --key Theme | grep . > "$ST/splash"
  touch "$ST/saved"
fi

echo "1/3 Icons"
rm -rf "$IC"; dirs=""; body=""
for n in 22 24 32 48 64; do
  src="/usr/share/icons/Papirus/${n}x${n}/places"; [ -d "$src" ] || continue
  mkdir -p "$IC/${n}x${n}/places"
  for f in "$src"/folder-indigo*.svg "$src"/user-indigo*.svg; do [ -e "$f" ] || continue; b="$(basename "$f")"; ln -s "$f" "$IC/${n}x${n}/places/${b/-indigo/}"; done
  dirs="$dirs${n}x${n}/places,"; body="$body
[${n}x${n}/places]
Context=Places
Size=$n
Type=Fixed
"
done
if [ -e "$IC/48x48/places/folder.svg" ]; then
  printf '[Icon Theme]\nName=Torii\nComment=Papirus with indigo folders\nInherits=Papirus-Dark,breeze-dark,hicolor\nDirectories=%s\n%s' "${dirs%,}" "$body" > "$IC/index.theme"; icons Torii
else rm -rf "$IC"; icons Papirus-Dark; echo "   Indigo folders not found, so plain Papirus is set."; fi

echo "2/3 Login image"
rm -rf "$LF"; mkdir -p "$(dirname "$LF")"; cp -r "$HERE/rice.torii.splash" "$LF"
if ffmpeg -nostdin -v error -y -ss 2 -i "$S/wallpapers/snowlit-torii-gate.mp4" -frames:v 1 -vf scale=-2:1200 -q:v 2 "$LF/contents/splash/scene.jpg"; then
  kwriteconfig6 --file ksplashrc --group KSplash --key Theme rice.torii.splash;
else rm -rf "$LF"; echo "   Skipped (couldn't read the video)."; fi

echo "3/3 Wallpaper extras (the desktop blinks once)"
T0="$(date '+%F %T')"
systemctl --user stop plasma-plasmashell.service
rm -rf "${PD:?}/$ID"; cp -r "$HERE/$ID" "$PD/"; chmod u+x "$PD/$ID/contents/ui/overlay/commandMonitor" "$PD/$ID/contents/ui/tools/gdbus_get_signal.sh"
systemctl --user start plasma-plasmashell.service; sleep 6
P0="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"; sleep 12
P1="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"
{ echo "pid: $P0 -> $P1"; echo "icons: $(kreadconfig6 --file kdeglobals --group Icons --key Theme)"; echo "week: $(sh "$PD/$ID/contents/ui/overlay/commits.sh")"
  journalctl --user -u plasma-plasmashell --since "$T0" --no-pager -o cat | grep -iE 'torii|cava|mpris|shader|overlay' | tail -30; } > "$LOG" 2>&1
if [ "$P0" != "$P1" ] || [ "${P1:-0}" = 0 ]; then undo; die "Plasma didn't accept it, so everything is back as it was. Tell Claude: check the log."; fi
echo "Done. Play a song to see its name. The login image shows next time you log in."
