#!/bin/bash
# Installs (or updates) core3.service as a systemd user service with crash
# auto-restart, and makes it start at boot. Safe to re-run. Does NOT start
# or restart a running server - see the commands printed at the end.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
UNIT_DIR="$HOME/.config/systemd/user"

chmod +x "$HERE/on-exit.sh" "$HERE/core3-console"
mkdir -p "$UNIT_DIR" "$HOME/Projects/swgemu/Logs"
install -m 644 "$HERE/core3.service" "$UNIT_DIR/core3.service"
systemctl --user daemon-reload
systemctl --user enable core3.service

if [ "$(loginctl show-user "$USER" -p Linger --value 2>/dev/null)" != "yes" ]; then
  echo "==> Enabling linger so core3 starts at boot without a login..."
  loginctl enable-linger "$USER" || sudo loginctl enable-linger "$USER"
fi

cat <<EOF
==> core3.service installed and enabled at boot.

If core3 is currently running by hand, stop it first (Ctrl+C / "exit"), then:
  systemctl --user start core3          # start
  systemctl --user status core3         # is it up, how many restarts
  tail -f ~/Projects/swgemu/Logs/core3.log
  $HERE/core3-console "shutdown 5"      # console commands
  systemctl --user stop core3           # clean save-and-stop, stays down
  cat ~/Projects/swgemu/Logs/core3-crashes.log
EOF
