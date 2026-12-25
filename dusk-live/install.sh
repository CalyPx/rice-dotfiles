#!/usr/bin/env bash
# Ronin: samurai live wallpaper, black and silver theme, audio visualizer, livelier window animations.
# Run:  bash ~/rice-dotfiles/dusk-live/install.sh      Undo:  bash ~/rice-dotfiles/dusk-live/undo.sh
# The only web download is the wallpaper video. Missing packages come from your configured Fedora repos.
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
C="$HOME/.config"; P="$HOME/.local/share/plasma"; V="$HOME/.local/share/wallpapers/samurai-spirit.mp4"
WP=luisbocanegra.smart.video.wallpaper.reborn; AV=luisbocanegra.audio.visualizer
STATE="$HOME/.local/state/dusk-live"
FILES="kitty/kitty.conf starship.toml cava/config btop/btop.conf btop/themes/dusk.theme zsh/rice.zsh fastfetch/config.jsonc"
log()  { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31mXX %s\033[0m\n' "$*"; exit 1; }
[ "$(id -u)" -ne 0 ] || die "Run this without sudo."
for c in kwriteconfig6 plasma-apply-colorscheme curl; do command -v $c >/dev/null || die "$c not found. Nothing was changed."; done
systemctl --user is-active -q plasma-plasmashell.service || die "Plasma isn't running as a user service. Nothing was changed."

log "1/6 Packages"
need=()
for p in cava python3-websockets qt6-qtwebsockets-devel qt6-qtmultimedia qt6-qt5compat; do rpm -q "$p" >/dev/null 2>&1 || need+=("$p"); done
command -v ffprobe >/dev/null || need+=(ffmpeg-free)
if [ ${#need[@]} -gt 0 ]; then echo "Missing: ${need[*]}"; sudo dnf install -y "${need[@]}" || die "Package install failed. Your desktop was not changed."; else echo "All present."; fi

log "2/6 Wallpaper video"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT; F="$TMP/v.mp4"
ok_video() {  # must be a real mp4 with exactly one 3840x2160 video stream, a sane size, and it must play
  [ -s "$1" ] && [ "$(stat -Lc %s "$1")" -lt 60000000 ] || return 1
  [ "$(file -bL --mime-type "$1")" = video/mp4 ] || return 1
  [ "$(ffprobe -v error -select_streams v -show_entries stream=width,height -of csv=p=0 "$1" 2>/dev/null | head -1)" = "3840,2160" ]
}
if ! ok_video "$V"; then
  curl -fL --proto '=https' --proto-redir '=https' --max-filesize 60000000 -A "Mozilla/5.0" -o "$F" https://motionbgs.com/dl/4k/2763
  if ! ok_video "$F"; then
    D="$(ls -t "$HOME"/Downloads/*samurai-spirit*.mp4 2>/dev/null | head -1)"
    [ -n "$D" ] && cp "$D" "$F"
    ok_video "$F" || die "Couldn't get a valid video. Download the 4K file from https://motionbgs.com/samurai-spirit-under-the-moon, then run this again. Your desktop was not changed."
  fi
else cp "$V" "$F"; fi
ffmpeg -nostdin -v error -i "$F" -frames:v 30 -f null - || die "Fedora can't play this video yet (missing codec). Your desktop was not changed. Tell Claude: codec."
echo "Video checked: real 4K mp4, plays fine."

log "3/6 Saving your current setup"
mkdir -p "$STATE"
if [ ! -e "$STATE/saved" ]; then   # keep the original even if this script is run twice
  ( cd "$C" && for f in plasma-org.kde.plasma.desktop-appletsrc kwinrc kdeglobals plasmarc $FILES; do [ ! -e "$f" ] || cp -aL --parents "$f" "$STATE/" || exit 1; done ) || die "Could not save your setup. Nothing was changed."
  touch "$STATE/saved"
fi
echo "Saved in $STATE"

log "4/6 Copying files"
mkdir -p "$P/wallpapers" "$P/plasmoids" "$(dirname "$V")" "$HOME/.local/share/color-schemes"
rm -rf "${P:?}/wallpapers/$WP" "${P:?}/plasmoids/$AV"
cp -r "$HERE/plugins/$WP" "$P/wallpapers/" && cp -r "$HERE/plugins/$AV" "$P/plasmoids/" && cp "$F" "$V" || die "Copy failed. Run undo.sh."
chmod u+x "$P/plasmoids/$AV/contents/ui/tools/commandMonitor" "$P/wallpapers/$WP/contents/ui/tools/gdbus_get_signal.sh"

log "5/6 Black and silver theme, window animations"
sed -f "$HERE/recolor.sed" "$HERE/../files/.local/share/color-schemes/Dusk.colors" > "$HOME/.local/share/color-schemes/Ronin.colors"
plasma-apply-colorscheme Ronin
plasma-apply-desktoptheme default >/dev/null 2>&1   # Breeze panel, so the bar follows the new colours
for f in $FILES; do [ -e "$C/$f" ] && sed -i --follow-symlinks -f "$HERE/recolor.sed" "$C/$f"; done
pkill -USR1 -x kitty 2>/dev/null                    # open kitty windows reload their colours
K() { kwriteconfig6 --file kwinrc --group "$1" --key "$2" "$3"; }
K Plugins wobblywindowsEnabled true
K Effect-wobblywindows WobblynessLevel 1
K Plugins kwin4_effect_scaleEnabled false
K Plugins glideEnabled true
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true

log "6/6 Wallpaper and visualizer (the desktop blinks once)"
systemctl --user restart plasma-plasmashell.service
sleep 8
JS="$(sed "s|@VIDEO@|file://$V|" "$HERE/apply.js")"
R="$(busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$JS" 2>&1)"
echo "$R"
P0="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"
sleep 12
P1="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"
if [ "$P0" != "$P1" ] || [ "${P1:-0}" = 0 ] || ! grep -q "wallpaper:$WP" <<<"$R"; then
  echo; echo "Plasma did not accept it. Putting everything back."
  bash "$HERE/undo.sh"
  die "Reverted. Send Claude the lines above."
fi
grep -q visualizer:ok <<<"$R" || echo "Note: the wallpaper worked but the visualizer was not added."

log "Done. Open a new terminal to see the new prompt."
echo "Undo any time:  bash ~/rice-dotfiles/dusk-live/undo.sh"
if [ -t 0 ] && [ -f "$HOME/.local/share/rice-setup/backup.sh" ]; then
  read -rp "Back up to your private GitHub repo now? Your last backup is from October. [y/N] " a
  case "$a" in [yY]*) bash "$HOME/.local/share/rice-setup/backup.sh";; esac
fi
