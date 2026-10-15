#!/usr/bin/env bash
# Install the Bibata cursor (white "Ice" variant: visible on the dark wallpaper) and apply it. Re-runnable.
# Run:  bash ~/.local/share/rice-setup/cursor.sh
set -u
have() { command -v "$1" >/dev/null 2>&1; }
THEME="Bibata-Modern-Ice"
found() { [ -d "/usr/share/icons/$THEME" ] || [ -d "$HOME/.local/share/icons/$THEME" ]; }

if ! found; then
  echo "Installing Bibata cursors (sudo asks for your password)..."
  sudo dnf install -y bibata-cursor-themes >/dev/null 2>&1 || true
fi
if ! found; then
  echo "Not in the Fedora repo; downloading from the project's GitHub release..."
  mkdir -p "$HOME/.local/share/icons"; T="$(mktemp -d)"
  curl -fL -o "$T/b.tar.xz" "https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/$THEME.tar.xz" \
    && tar -xf "$T/b.tar.xz" -C "$HOME/.local/share/icons"
fi
found || { echo "Could not get $THEME. Tell me and I'll pick another way."; exit 1; }

plasma-apply-cursortheme "$THEME"
kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 24
mkdir -p "$HOME/.config/environment.d"
printf 'XCURSOR_THEME=%s\nXCURSOR_SIZE=24\n' "$THEME" > "$HOME/.config/environment.d/91-cursor.conf"
echo "Done. Log out and back in once so every app (including browsers and kitty) picks it up."
