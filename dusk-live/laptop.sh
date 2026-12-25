#!/usr/bin/env bash
# Repairs (cursor, dead bar widget, lighter wallpaper video), lock + login screens, Brave new tab page, and the work command.
# Leaves the terminal, VS Code, Dusk colours, launcher and shortcuts alone.
# Set up:  bash ~/rice-dotfiles/dusk-live/laptop.sh
# Undo:    bash ~/rice-dotfiles/dusk-live/laptop.sh undo
CURSOR_SUM=a68cae60c4dc706350e194ebc91c5fe48bc7bc9d59e119555834a2a7ee5078ef
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; LOG="$HERE/laptop-log.txt"
C="$HOME/.config"; S="$HOME/.local/share"; ST="$HOME/.local/state/dusk-laptop"; RC=plasma-org.kde.plasma.desktop-appletsrc
OLD="$S/wallpapers/snowlit-torii-gate.mp4"; NEW="$S/wallpapers/snowlit-torii-gate-1200.mp4"
LOCK=rice.torii.lock; SYS=/usr/share/plasma/wallpapers; CUR=Bibata-Modern-Ice; LCONF=/etc/plasmalogin.conf
step() { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
note() { printf '   %s\n' "$*"; }
die()  { printf '\033[1;31mXX %s\033[0m\n' "$*"; exit 1; }
shell_ok() { local a b; sleep 6; a="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"; sleep 12; b="$(systemctl --user show -p MainPID --value plasma-plasmashell.service)"; echo "pid: $a -> $b" >> "$LOG"; [ "$a" = "$b" ] && [ "${b:-0}" != 0 ]; }
desktop_back() { systemctl --user stop plasma-plasmashell.service; cp -a "$ST/$RC" "$C/$RC"; systemctl --user start plasma-plasmashell.service; }
[ "$(id -u)" -ne 0 ] || die "Run this without sudo. It asks for your password only for the login screen."

if [ "${1:-}" = undo ]; then
  [ -e "$ST/saved" ] || die "Nothing to undo."
  desktop_back
  if [ -e "$ST/kscreenlockerrc" ]; then cp -a "$ST/kscreenlockerrc" "$C/"; else rm -f "$C/kscreenlockerrc"; fi
  plasma-apply-cursortheme "$(cat "$ST/cursor")" >/dev/null 2>&1
  if [ -e "$ST/login-changed" ]; then
    if [ -e "$ST/plasmalogin.conf" ]; then sudo install -m 644 "$ST/plasmalogin.conf" "$LCONF"; else sudo rm -f "$LCONF"; fi; sudo rm -rf "${SYS:?}/$LOCK"
  fi
  rm -rf "$S/plasma/wallpapers/$LOCK" "$S/torii-newtab" "$NEW"; cmp -s "$HERE/work" "$HOME/.local/bin/work" && rm -f "$HOME/.local/bin/work"
  rm -rf "$ST"; echo "Back to how it was. If you added the new tab page to Brave, remove it in brave://extensions."; exit
fi

[ -s "$OLD" ] || die "The Torii video is missing. Nothing was changed."
grep -q '^wallpaperplugin=rice.torii.live' "$C/$RC" || die "The Torii wallpaper isn't active. Nothing was changed."
: > "$LOG"
if [ ! -e "$ST/saved" ]; then
  mkdir -p "$ST" && cp -aL "$C/$RC" "$ST/" || die "Couldn't save your setup. Nothing was changed."
  if [ -e "$C/kscreenlockerrc" ]; then cp -aL "$C/kscreenlockerrc" "$ST/"; fi
  t="$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme)"; echo "${t:-breeze_cursors}" > "$ST/cursor"; touch "$ST/saved"
fi

step "1/6 Cursor"
if [ ! -d "$S/icons/$CUR" ] && [ ! -d "/usr/share/icons/$CUR" ]; then
  if echo "$CURSOR_SUM  $HERE/cursor/$CUR.tar.xz" | sha256sum -c --status; then mkdir -p "$S/icons"; tar xJf "$HERE/cursor/$CUR.tar.xz" -C "$S/icons" --no-same-owner; else note "Cursor file doesn't match the one that was checked, so it was skipped."; fi
fi
if [ -d "$S/icons/$CUR" ] || [ -d "/usr/share/icons/$CUR" ]; then plasma-apply-cursortheme "$CUR"; kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 24; fi

step "2/6 Lighter wallpaper video (1 to 3 minutes, the fans may spin up)"
len() { ffprobe -v error -show_entries format=duration -of csv=p=0 "$1" 2>/dev/null | cut -d. -f1; }
same() { local a b; a="$(len "$OLD")"; b="$(len "$1")"; [ -n "$a" ] && [ -n "$b" ] && [ $((a - b)) -le 1 ] && [ $((b - a)) -le 1 ]; }
if ! same "$NEW"; then
  T="$S/wallpapers/.torii-tmp.mp4"
  ffmpeg -nostdin -v error -stats -y -i "$OLD" -an -vf "scale=1920:1200:force_original_aspect_ratio=increase:flags=lanczos,crop=1920:1200" -c:v libsvtav1 -preset 6 -crf 22 -g 150 -pix_fmt yuv420p "$T"; echo
  if same "$T" && ffmpeg -nostdin -v error -i "$T" -frames:v 30 -f null -; then mv "$T" "$NEW"; else rm -f "$T"; note "Couldn't make it, so the 4K video stays."; fi
fi
if [ -s "$NEW" ]; then note "$(du -h "$OLD" | cut -f1) 4K video -> $(du -h "$NEW" | cut -f1) at your screen's size"; fi

step "3/6 Top bar and wallpaper (the desktop blinks once)"
T0="$(date '+%F %T')"
systemctl --user stop plasma-plasmashell.service
n=""; [ -s "$NEW" ] && n="file://$NEW"
python3 "$HERE/tidy.py" "$C/$RC" "file://$OLD" "$n" | tee -a "$LOG"
systemctl --user start plasma-plasmashell.service
if ! shell_ok; then desktop_back; note "Plasma didn't like that change, so the bar and wallpaper are back as they were. Tell Claude: check the log."; fi
journalctl --user -u plasma-plasmashell --since "$T0" --no-pager -o cat | grep -iE 'Stream #|libav|dav1d|torii|colorizer|error|vaapi' | tail -25 >> "$LOG" 2>&1

step "4/6 Lock screen"
L="$S/plasma/wallpapers/$LOCK"; rm -rf "$L"; mkdir -p "$S/plasma/wallpapers"; cp -r "$HERE/$LOCK" "$L"
IMG="$L/contents/ui/scene.jpg"
if ffmpeg -nostdin -v error -y -ss 2 -i "$OLD" -frames:v 1 -vf "scale=1920:1200:force_original_aspect_ratio=increase:flags=lanczos,crop=1920:1200" -q:v 2 "$IMG"; then
  kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin "$LOCK"
  kwriteconfig6 --file kscreenlockerrc --group Greeter --group LnF --group General --key alwaysShowClock --type bool false
  note "Done. Press Super+Shift+L to see it."
else rm -rf "$L"; note "Couldn't read the video, so the lock screen stays as it was."; fi

step "5/6 Login screen"
if [ ! -s "$IMG" ]; then note "Skipped."
elif ! systemctl is-active -q plasmalogin.service; then note "Skipped: this laptop doesn't use Plasma's own login screen."; echo "login: $(readlink /etc/systemd/system/display-manager.service)" >> "$LOG"
else
  note "This needs your password, because the login screen belongs to the system."
  if [ ! -e "$ST/login-changed" ] && [ -e "$LCONF" ]; then cp -L "$LCONF" "$ST/plasmalogin.conf" || die "Couldn't save the login settings, so the login screen wasn't changed."; fi
  if sudo true; then
    touch "$ST/login-changed"
    sudo rm -rf "${SYS:?}/$LOCK"; sudo mkdir -p "$SYS"; sudo cp -r --no-preserve=mode,ownership "$L" "$SYS/"; sudo chmod -R u=rwX,go=rX "$SYS/$LOCK"
    sudo kwriteconfig6 --file "$LCONF" --group Greeter --key WallpaperPluginId "$LOCK"
    sudo kwriteconfig6 --file "$LCONF" --group Greeter --key ShowClock --type bool false
    sudo chmod 644 "$LCONF"; note "Done. You'll see it next time you log out or restart."
  else note "Skipped."; fi
fi

step "6/6 New tab page and the work command"
rm -rf "$S/torii-newtab"; cp -r "$HERE/torii-newtab" "$S/"; cp "$IMG" "$S/torii-newtab/scene.jpg" 2>/dev/null
mkdir -p "$HOME/.local/bin"
if [ -e "$HOME/.local/bin/work" ] && ! grep -q 'Sets up a coding session' "$HOME/.local/bin/work"; then note "You already have a command called work, so I left it alone."; else install -m 755 "$HERE/work" "$HOME/.local/bin/work"; note "work is ready. Try: work portfolio"; fi
note "New tab page: in Brave open brave://extensions, turn on Developer mode, click Load unpacked, and choose:"
note "$S/torii-newtab"
step "Done. Log out and back in once so every app picks up the new cursor."
