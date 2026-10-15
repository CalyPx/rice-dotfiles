#!/usr/bin/env bash
# GitHub over SSH + signed commits. You do the login steps in the browser yourself; nothing here handles passwords.
# Run:  bash ~/.local/share/rice-setup/github.sh
set -u
log()  { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

have gh || sudo dnf install -y gh || { warn "gh missing, stopping."; exit 1; }
email="$(git config --global user.email)"
[ -n "$email" ] || { read -rp "git email: " email; git config --global user.email "$email"; }

log "SSH key"
mkdir -p "$HOME/.ssh"; chmod 700 "$HOME/.ssh"
if [ ! -f "$HOME/.ssh/id_ed25519" ]; then
  echo "Choose a passphrase when asked (recommended). You won't need to retype it often."
  ssh-keygen -t ed25519 -C "$email" -f "$HOME/.ssh/id_ed25519"
fi

log "GitHub login (opens a browser code flow)"
gh auth status >/dev/null 2>&1 || gh auth login -h github.com -p ssh -w
gh auth refresh -h github.com -s admin:public_key -s admin:ssh_signing_key

log "Uploading your public key (sign-in + commit signing)"
gh ssh-key add "$HOME/.ssh/id_ed25519.pub" --title "$(hostname) auth"    --type authentication 2>/dev/null || true
gh ssh-key add "$HOME/.ssh/id_ed25519.pub" --title "$(hostname) signing" --type signing        2>/dev/null || true

log "Git: sign commits with that key"
git config --global gpg.format ssh
git config --global user.signingkey "$HOME/.ssh/id_ed25519.pub"
git config --global commit.gpgsign true
git config --global tag.gpgsign true
echo "$email $(cat "$HOME/.ssh/id_ed25519.pub")" > "$HOME/.ssh/allowed_signers"
git config --global gpg.ssh.allowedSignersFile "$HOME/.ssh/allowed_signers"

log "Test"
ssh -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 | head -2
echo
echo "Done. Clone with:  gcl git@github.com:USER/REPO.git     (new commits show 'Verified' on GitHub)"
