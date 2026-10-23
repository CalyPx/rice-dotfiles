#!/usr/bin/env bash
# Re-apply the microphone settings after every sleep/hibernate. Needs sudo (installs a system service).
# Run once:  bash ~/.local/share/rice-setup/mic-resume.sh
set -u
sudo tee /etc/systemd/system/mic-resume.service >/dev/null <<'EOS'
[Unit]
Description=Re-apply microphone mixer settings after resume
After=suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target

[Service]
Type=oneshot
ExecStart=/bin/sh -c 'sleep 3; amixer -c sofhdadsp sset "Internal Mic" cap; amixer -c sofhdadsp sset "Internal Mic Boost" 0; amixer -c sofhdadsp sset Capture 28%'

[Install]
WantedBy=suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
EOS
sudo systemctl daemon-reload
sudo systemctl enable mic-resume.service
echo "Done. Test: close the lid (or run 'systemctl suspend'), wake it, then check:"
echo "  amixer -c sofhdadsp sget 'Internal Mic' | grep -m1 Capture    (should say [on])"
