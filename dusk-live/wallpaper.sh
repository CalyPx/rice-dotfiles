#!/usr/bin/env bash
# Snowlit Torii Gate live wallpaper only. Theme, widgets, animations and shortcuts are not touched.
# Set it:   bash ~/rice-dotfiles/dusk-live/wallpaper.sh
# Undo it:  bash ~/rice-dotfiles/dusk-live/wallpaper.sh undo
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; LOG="$HERE/wallpaper-log.txt"
C="$HOME/.config"; V="$HOME/.local/share/wallpapers/snowlit-torii-gate.mp4"
WP=luisbocanegra.smart.video.wallpaper.reborn; PD="$HOME/.local/share/plasma/wallpapers"; ENVF="$C/plasma-workspace/env/$WP.sh"
die() { printf '\033[1;31mXX %s\033[0m\n' "$*"; exit 1; }
js() { busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$1" 2>&1; }
undo() {  # back to the still wallpaper that was set before
  js 'var ds=desktops();for(var i=0;i<ds.length;i++){if(ds[i].screen>=0)ds[i].wallpaperPlugin="org.kde.image";}print("ok");' >/dev/null
  rm -f "$ENVF"; systemctl --user unset-environment QT_DISABLE_HW_TEXTURES_CONVERSION
}
[ "$(id -u)" -ne 0 ] || die "Run this without sudo."
if [ "${1:-}" = undo ]; then undo; echo "Your still wallpaper is back."; exit 0; fi
need=()
for p in qt6-qtmultimedia qt6-qt5compat; do rpm -q "$p" >/dev/null 2>&1 || need+=("$p"); done
command -v ffprobe >/dev/null || need+=(ffmpeg-free)
[ ${#need[@]} -eq 0 ] || sudo dnf install -y "${need[@]}" || die "Package install failed. Nothing was changed."
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT; F="$TMP/v.mp4"
ok_video() {  # must be a real mp4 with a 3840x2160 video stream and a sane size
  [ -s "$1" ] && [ "$(stat -Lc %s "$1")" -lt 120000000 ] || return 1
  [ "$(file -bL --mime-type "$1")" = video/mp4 ] || return 1
  [ "$(ffprobe -v error -select_streams v -show_entries stream=width,height -of csv=p=0 "$1" 2>/dev/null | head -1)" = "3840,2160" ]
}
if ! ok_video "$V"; then
  echo "Downloading the wallpaper (61 MB)..."
  curl -fL --proto '=https' --proto-redir '=https' --max-filesize 120000000 -A "Mozilla/5.0" -o "$F" https://motionbgs.com/dl/4k/9011
  ok_video "$F" || die "The download isn't a valid 4K video. Nothing was changed."
  ffmpeg -nostdin -v error -i "$F" -frames:v 30 -f null - || die "This video won't decode. Nothing was changed."
  mkdir -p "$(dirname "$V")" && cp "$F" "$V" || die "Copy failed. Nothing was changed."
fi
mkdir -p "$PD" && rm -rf "${PD:?}/$WP" && cp -r "$HERE/plugins/$WP" "$PD/" || die "Couldn't copy the plugin. Your wallpaper was not changed."
chmod u+x "$PD/$WP/contents/ui/tools/gdbus_get_signal.sh"
# The plugin's documented fix for videos that don't show (its "Disable hardware textures conversion" option)
mkdir -p "$(dirname "$ENVF")"; echo 'export QT_DISABLE_HW_TEXTURES_CONVERSION=1' > "$ENVF"
systemctl --user set-environment QT_DISABLE_HW_TEXTURES_CONVERSION=1

T0="$(date '+%F %T')"
echo "Setting it (the desktop blinks once, about 20 seconds)..."
systemctl --user restart plasma-plasmashell.service; sleep 8
R="$(js 'var ds=desktops(),o="";for(var i=0;i<ds.length;i++){var d=ds[i];if(d.screen<0)continue;d.wallpaperPlugin="'$WP'";d.currentConfigGroup=["Wallpaper","'$WP'","General"];d.writeConfig("VideoUrls",JSON.stringify([{filename:"file://'$V'",enabled:true,duration:0,customDuration:0,playbackRate:0,alternativePlaybackRate:0,loop:true}]));d.writeConfig("LastVideoPosition",0);d.writeConfig("PauseMode",0);d.writeConfig("MuteMode",5);d.writeConfig("FillMode",2);d.reloadConfig();o+=" wallpaper:"+d.wallpaperPlugin;}print(o);')"
P0="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"; sleep 12
P1="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"
{ echo "result: $R"; echo "pid: $P0 -> $P1"
  ffprobe -v error -select_streams v -show_entries stream=codec_name,profile,pix_fmt,r_frame_rate -of csv=p=0 "$V"
  lspci -k 2>/dev/null | grep -EA3 'VGA|3D|Display'
  rpm -qa 2>/dev/null | grep -E '^(ffmpeg|libavcodec|qt6-qtmultimedia|libva-|mesa-va|plasma-workspace-6|akmod-nvidia)' | sort
  journalctl --user -u plasma-plasmashell --since "$T0" --no-pager -o cat | grep -iE 'video|ffmpeg|media|codec|vaapi|cuda|vulkan|nvdec|egl|smart' | tail -60; } > "$LOG" 2>&1
if [ "$P0" != "$P1" ] || [ "${P1:-0}" = 0 ] || ! grep -q "wallpaper:$WP" <<<"$R"; then
  undo; die "Plasma didn't accept it, so your still wallpaper is back. Tell Claude: check the log."
fi
echo "Done. Minimise your windows and look. If it's black, tell Claude: check the log."
