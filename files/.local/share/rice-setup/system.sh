#!/usr/bin/env bash
# System setup: updates + firmware, media codecs, battery charge limit, Flathub, snapshots, Nepali typing.
# Needs sudo (asks once). Safe to re-run; each step checks first.
# Run:  bash ~/.local/share/rice-setup/system.sh
set -u
log()  { printf '\n\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
KW=kwriteconfig6; have $KW || KW=kwriteconfig5
FED="$(rpm -E %fedora)"
sudo -v || { warn "sudo needed"; exit 1; }

log "1/6 Updates + firmware"
sudo dnf upgrade --refresh -y
if have fwupdmgr; then
  sudo fwupdmgr refresh --force >/dev/null 2>&1
  fwupdmgr get-updates 2>&1 | tail -15
  echo "(Firmware updates listed above, if any. Apply later with:  sudo fwupdmgr update)"
fi

log "2/6 RPM Fusion + media codecs + video hardware decode"
rpm -q rpmfusion-free-release >/dev/null 2>&1 || sudo dnf install -y "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$FED.noarch.rpm"
rpm -q rpmfusion-nonfree-release >/dev/null 2>&1 || sudo dnf install -y "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$FED.noarch.rpm"
if rpm -q ffmpeg-free >/dev/null 2>&1; then sudo dnf swap -y ffmpeg-free ffmpeg --allowerasing; else rpm -q ffmpeg >/dev/null 2>&1 || sudo dnf install -y ffmpeg --allowerasing; fi
sudo dnf install -y gstreamer1-plugins-bad-freeworld libva-utils intel-media-driver 2>&1 | tail -3 || warn "some codec packages missing (ok)"

log "3/6 Battery charge limit (80%)"
BAT=""
for b in /sys/class/power_supply/BAT*; do [ -e "$b/charge_control_end_threshold" ] && BAT="$b" && break; done
if [ -n "$BAT" ]; then
  echo 80 | sudo tee "$BAT/charge_control_end_threshold" >/dev/null
  sudo tee /etc/systemd/system/battery-limit.service >/dev/null <<EOF
[Unit]
Description=Limit battery charge to 80%
After=multi-user.target
[Service]
Type=oneshot
ExecStart=/bin/sh -c 'for b in /sys/class/power_supply/BAT*; do [ -w "\$b/charge_control_end_threshold" ] && echo 80 > "\$b/charge_control_end_threshold"; done'
[Install]
WantedBy=multi-user.target
EOF
  sudo systemctl daemon-reload && sudo systemctl enable battery-limit.service >/dev/null 2>&1
  echo "Charge limit now: $(cat "$BAT/charge_control_end_threshold")%  (persists after reboot)"
  echo "To change: edit 80 in /etc/systemd/system/battery-limit.service, or set 100 before a trip."
else
  warn "No charge limit control found on this kernel. Tell me your exact model and I'll find the right way."
fi

log "4/6 Flathub"
have flatpak || sudo dnf install -y flatpak
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo 2>/dev/null && echo "Flathub added (Discover and 'flatpak install' now work)"

log "5/6 Snapshots (undo a bad update)"
if [ "$(findmnt -no FSTYPE / 2>/dev/null)" = "btrfs" ]; then
  sudo dnf install -y snapper btrfs-assistant python3-dnf-plugin-snapper 2>&1 | tail -2
  if ! sudo snapper list-configs 2>/dev/null | grep -q '^root'; then
    sudo snapper -c root create-config / && \
    sudo snapper -c root set-config TIMELINE_LIMIT_HOURLY=2 TIMELINE_LIMIT_DAILY=4 TIMELINE_LIMIT_WEEKLY=2 TIMELINE_LIMIT_MONTHLY=0 TIMELINE_LIMIT_YEARLY=0 NUMBER_LIMIT=8
  fi
  sudo systemctl enable --now snapper-timeline.timer snapper-cleanup.timer >/dev/null 2>&1
  sudo snapper -c root create -d "after system.sh" 2>/dev/null && echo "Snapshot taken. Browse/restore with the app 'Btrfs Assistant'."
else
  warn "Root is not btrfs ($(findmnt -no FSTYPE / 2>/dev/null)); skipping snapshots. Tell me and I'll pick another way."
fi

log "6/6 Nepali typing (fcitx5)"
sudo dnf install -y fcitx5 fcitx5-m17n fcitx5-configtool kcm-fcitx5 m17n-db-extras 2>&1 | tail -2
# KDE Wayland: use fcitx5 as the input method
$KW --file kwinrc --group Wayland --key InputMethod /usr/share/applications/org.fcitx.Fcitx5.desktop
# switch key = Ctrl+Alt+Space (Ctrl+Space is used by your shell, Super+Space by the launcher)
if [ ! -f "$HOME/.config/fcitx5/config" ]; then
  mkdir -p "$HOME/.config/fcitx5"
  printf '[Hotkey/TriggerKeys]\n0=Control+Alt+space\n' > "$HOME/.config/fcitx5/config"
fi

echo
log "Done. Log out and back in once, then:"
echo " - Nepali: open 'Fcitx 5 Configuration' > Input Method > untick 'Only show current language' > add 'Nepali (Romanized)' or 'Nepali (Traditional)' (m17n)."
echo "   Switch with Ctrl+Alt+Space. In a text box type 'namaste' with Romanized and it becomes नमस्ते."
echo " - Battery: Settings > Power Management also shows the charge limit."
echo " - Power/GPU state (read-only check):  powerprofilesctl get ; nvidia-smi -L"
