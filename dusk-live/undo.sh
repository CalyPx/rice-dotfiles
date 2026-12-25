#!/usr/bin/env bash
# Puts the desktop, theme and terminal colours back to how they were before install.sh.
set -u
C="$HOME/.config"; P="$HOME/.local/share/plasma"; STATE="$HOME/.local/state/dusk-live"
[ -e "$STATE/saved" ] || { echo "No saved setup found; nothing to undo."; exit 1; }
OLD="$(sed -n '/^\[General\]/,/^\[/s/^ColorScheme=//p' "$STATE/kdeglobals" | head -1)"
[ -n "$OLD" ] && plasma-apply-colorscheme "$OLD"
systemctl --user stop plasma-plasmashell.service
( cd "$STATE" && find . -type f ! -name saved -exec cp -a --parents {} "$C/" \; ) || { systemctl --user start plasma-plasmashell.service; echo "Restore failed; saved files are still in $STATE"; exit 1; }
rm -rf "$P/wallpapers/luisbocanegra.smart.video.wallpaper.reborn" "$P/plasmoids/luisbocanegra.audio.visualizer"
rm -f "$HOME/.local/share/wallpapers/samurai-spirit.mp4" "$HOME/.local/share/color-schemes/Ronin.colors" "$STATE/saved"
systemctl --user start plasma-plasmashell.service
pkill -USR1 -x kitty 2>/dev/null
busctl --user call org.kde.KWin /KWin org.kde.KWin reconfigure >/dev/null 2>&1 || true
echo "Your old desktop is back."
