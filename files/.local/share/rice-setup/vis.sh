#!/usr/bin/env bash
# Tidy the desktop widgets: clock top-left, visualizer as a borderless bottom strip, music box removed.
# Run:  bash ~/.local/share/rice-setup/vis.sh
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/files"
busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "$(cat "$SRC/desktop.js")"
echo "Waiting 20s so Plasma saves the new positions to disk (restarting too early throws them away)..."
sleep 20
echo "Reloading the shell so widget settings apply (screen flickers for a second)..."
systemctl --user restart plasma-plasmashell.service 2>/dev/null || { kquitapp6 plasmashell; sleep 1; (kstart plasmashell >/dev/null 2>&1 &); }
