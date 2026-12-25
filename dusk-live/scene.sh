#!/usr/bin/env bash
# Torii Live: the time standing behind the gate, and a music scene inside the wallpaper.
# Replaces the lantern clock and the bottom visualizer. Same video, same Dusk theme, same bar, launcher and shortcuts.
# Set up:  bash ~/rice-dotfiles/dusk-live/scene.sh
# Undo:    bash ~/rice-dotfiles/dusk-live/scene.sh undo
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; LOG="$HERE/scene-log.txt"
C="$HOME/.config"; PD="$HOME/.local/share/plasma/wallpapers"; ID=rice.torii.live; ST="$HOME/.local/state/dusk-scene"
RC=plasma-org.kde.plasma.desktop-appletsrc; VID="$HOME/.local/share/wallpapers/snowlit-torii-gate.mp4"
die() { printf '\033[1;31mXX %s\033[0m\n' "$*"; exit 1; }
undo() {
  [ -e "$ST/saved" ] || { echo "Nothing to undo."; return 1; }
  systemctl --user stop plasma-plasmashell.service; cp -a "$ST/$RC" "$C/$RC"
  rm -rf "${PD:?}/$ID"; rm -f "$ST/saved"; systemctl --user start plasma-plasmashell.service
}
[ "$(id -u)" -ne 0 ] || die "Run this without sudo."
if [ "${1:-}" = undo ]; then undo && echo "Back to the lantern clock and the simple visualizer."; exit; fi
[ -s "$VID" ] || die "The Torii video is missing. Run wallpaper.sh first. Nothing was changed."
need=()
for p in cava python3-websockets qt6-qtwebsockets-devel libksysguard; do rpm -q "$p" >/dev/null 2>&1 || need+=("$p"); done
[ ${#need[@]} -eq 0 ] || sudo dnf install -y --skip-unavailable "${need[@]}" || die "Package install failed. Nothing was changed."
mkdir -p "$ST" "$PD"
if [ ! -e "$ST/saved" ]; then cp -aL "$C/$RC" "$ST/$RC" || die "Couldn't save your setup. Nothing was changed."; touch "$ST/saved"; fi
rm -rf "${PD:?}/$ID"; cp -r "$HERE/$ID" "$PD/" || die "Copy failed. Your wallpaper was not changed."
chmod u+x "$PD/$ID/contents/ui/overlay/commandMonitor" "$PD/$ID/contents/ui/tools/gdbus_get_signal.sh"

echo "Setting it (the desktop blinks once, about 20 seconds)..."
T0="$(date '+%F %T')"
systemctl --user restart plasma-plasmashell.service; sleep 8
JS='var ds=desktops(),o="";for(var i=0;i<ds.length;i++){var d=ds[i];if(d.screen<0)continue;d.wallpaperPlugin="'$ID'";d.currentConfigGroup=["Wallpaper","'$ID'","General"];d.writeConfig("VideoUrls",JSON.stringify([{filename:"file://'$VID'",enabled:true,duration:0,customDuration:0,playbackRate:0,alternativePlaybackRate:0,loop:true}]));d.writeConfig("PauseMode",0);d.writeConfig("MuteMode",5);d.writeConfig("FillMode",2);d.reloadConfig();var ids=d.widgetIds;for(var k=0;k<ids.length;k++){var w=d.widgetById(ids[k]);if(w&&(w.type=="rice.lantern.clock"||w.type=="luisbocanegra.audio.visualizer"))w.remove();}o+=" wallpaper:"+d.wallpaperPlugin;}print(o);'
R="$(busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$JS" 2>&1)"
P0="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"; sleep 12
P1="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"
{ echo "result: $R"; echo "pid: $P0 -> $P1"; pgrep -a cava
  journalctl --user -u plasma-plasmashell --since "$T0" --no-pager -o cat | grep -iE 'torii|cava|shader|qsb|graphics|sensor|overlay' | tail -40; } > "$LOG" 2>&1
if [ "$P0" != "$P1" ] || [ "${P1:-0}" = 0 ] || ! grep -q "wallpaper:$ID" <<<"$R"; then undo; die "Plasma didn't accept it, so everything is back as it was. Tell Claude: check the log."; fi
echo "Done. Put on a song with real bass and minimise your windows."
