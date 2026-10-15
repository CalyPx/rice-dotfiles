#!/usr/bin/env bash
# Restore on a fresh Fedora: git clone git@github.com:<you>/rice-dotfiles.git ~/rice-dotfiles && bash ~/rice-dotfiles/restore.sh
set -e
cp -a "$(dirname "$0")/files/." "$HOME/"
echo "Files restored. Now: bash ~/.local/share/rice-setup/setup.sh   (installs packages, applies the desktop)"
echo "Then: bash ~/.local/share/rice-setup/ml.sh   and   bash ~/.local/share/rice-setup/github.sh"
