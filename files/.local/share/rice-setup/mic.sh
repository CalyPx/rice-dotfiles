#!/usr/bin/env bash
# Make the built-in microphone settings stick: a small user service sets them at every login.
# Run once:  bash ~/.local/share/rice-setup/mic.sh        (no sudo)
set -u
BIN="$HOME/.local/bin"; UNIT="$HOME/.config/systemd/user"
mkdir -p "$BIN" "$UNIT"

cat > "$BIN/mic-fix.sh" <<'EOS'
#!/usr/bin/env bash
# Uses the card NAME (sofhdadsp), not its number, because the number can change between boots.
C=sofhdadsp
for i in $(seq 1 20); do amixer -c "$C" scontrols >/dev/null 2>&1 && break; sleep 1; done
amixer -c "$C" sset 'Internal Mic' cap        >/dev/null
amixer -c "$C" sset 'Internal Mic Boost' 0     >/dev/null
amixer -c "$C" sset 'Capture' 28%              >/dev/null
sleep 2
wpctl set-mute   @DEFAULT_AUDIO_SOURCE@ 0 2>/dev/null
wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 0.6 2>/dev/null
EOS
chmod +x "$BIN/mic-fix.sh"

cat > "$UNIT/mic-fix.service" <<EOS
[Unit]
Description=Set built-in microphone levels
After=pipewire.service wireplumber.service
Wants=pipewire.service wireplumber.service

[Service]
Type=oneshot
ExecStart=$BIN/mic-fix.sh

[Install]
WantedBy=default.target
EOS

systemctl --user daemon-reload
systemctl --user enable mic-fix.service >/dev/null 2>&1
"$BIN/mic-fix.sh"
echo "Mic set now and at every login. Current state:"
amixer -c sofhdadsp sget 'Internal Mic' | grep -m1 Capture
amixer -c sofhdadsp sget 'Capture' | grep -m1 '%'
wpctl get-volume @DEFAULT_AUDIO_SOURCE@
