#!/usr/bin/env bash
# Back up the rice + dev configs to a PRIVATE GitHub repo (~/rice-dotfiles). Re-run any time to update it.
# Run:  bash ~/.local/share/rice-setup/backup.sh
set -u
D="$HOME/rice-dotfiles"; F="$D/files"
log()  { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }

# Everything here is relative to $HOME. No SSH keys, no tokens, no browser data.
LIST="
.local/share/rice-setup
.config/kitty
.config/starship.toml
.config/zsh
.zshrc
.config/fastfetch
.config/cava
.config/lazygit/config.yml
.config/btop/btop.conf
.config/btop/themes
.config/Code/User/settings.json
.config/Code/User/keybindings.json
.config/kdeglobals
.config/kwinrc
.config/kglobalshortcutsrc
.config/plasmarc
.config/klaunchrc
.config/plasma-org.kde.plasma.desktop-appletsrc
.config/plasma-workspace/env
.config/environment.d
.local/share/color-schemes
.gitconfig
"

mkdir -p "$F"
cd "$HOME" || exit 1
for p in $LIST; do
  [ -e "$p" ] || continue
  rm -rf -- "$F/$p"
  cp -aL --parents "$p" "$F/" 2>/dev/null
done
# Python venv is not backed up (rebuild with ml.sh). Extension list instead:
command -v code >/dev/null && code --list-extensions > "$D/vscode-extensions.txt" 2>/dev/null

# Safety scan: refuse to push if anything looks like a secret
if grep -rIEl --exclude=backup.sh '(ghp_[A-Za-z0-9]{20,}|github_pat_|sk-[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY|(API_KEY|SECRET|TOKEN|PASSWORD)=[^ ]{8,})' "$F" 2>/dev/null; then
  warn "Possible secret in the files listed above. NOT pushing. Remove it (or tell me) and re-run."
  exit 1
fi

cat > "$D/restore.sh" <<'EOF'
#!/usr/bin/env bash
# Restore on a fresh Fedora: git clone git@github.com:<you>/rice-dotfiles.git ~/rice-dotfiles && bash ~/rice-dotfiles/restore.sh
set -e
cp -a "$(dirname "$0")/files/." "$HOME/"
echo "Files restored. Now: bash ~/.local/share/rice-setup/setup.sh   (installs packages, applies the desktop)"
echo "Then: bash ~/.local/share/rice-setup/ml.sh   and   bash ~/.local/share/rice-setup/github.sh"
EOF
printf '# dotfiles\nFedora KDE "Dusk" rice. Restore: `bash restore.sh`, then run setup.sh from ~/.local/share/rice-setup.\nNo secrets or SSH keys are stored here.\n' > "$D/README.md"

cd "$D" || exit 1
[ -d .git ] || git init -q -b main
git add -A
if git diff --cached --quiet; then log "Nothing changed since the last backup."; else git commit -q -m "backup $(date +%F\ %H:%M)" && log "Committed."; fi

if ! git remote get-url origin >/dev/null 2>&1; then
  log "Creating private repo on GitHub"
  gh repo create rice-dotfiles --private --source=. --remote=origin --push || { warn "gh repo create failed"; exit 1; }
else
  git push -q origin main && log "Pushed."
fi
log "Done. Backup: $(gh repo view --json url -q .url 2>/dev/null)"
