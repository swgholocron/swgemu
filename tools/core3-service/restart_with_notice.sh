#!/bin/bash
# Restart (or shut down) the live server with player notice, through core3.service.
#
#   restart_with_notice.sh [--build] [--apply-tre] [--shutdown-only] [--dry-run]
#
# Timeline (minutes before shutdown):
#   10:00  "Server restart in 10 minutes"
#    5:00  "... in 5 minutes"
#    2:00  "... in 2 minutes"
#    1:00  "... in 60 seconds"
#    0:15  a broadcast every second, 15 down to 1; the "1" message says the server is shutting down now
#    0:00  clean stop through systemd (SIGINT, plus a second SIGINT because core3 ignores the first; final save), then:
#            --apply-tre      install TRE/*.tre.pending archives (holocron3 also into the client folder + manifest)
#            --build          rebuild core3; if the build fails the server still restarts on the existing binary
#            (default)        start core3.service again (crash watchdog) and wait for READY
#            --shutdown-only  leave it stopped
#   --dry-run  walk through every step without broadcasting, stopping, building or installing anything
#
# Cancel during the countdown:   touch ~/Projects/swgemu/Logs/restart.cancel
# Progress log:                  ~/Projects/swgemu/Logs/restart-with-notice.log
#
# Run it detached so closing the terminal does not stop the countdown, e.g.:
#   systemd-run --user --unit=core3-restart ~/Projects/swgemu/tools/core3-service/restart_with_notice.sh --build --apply-tre
set -uo pipefail

ROOT="$HOME/Projects/swgemu"
PIPE="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/core3.console"
CORE_LOG="$ROOT/Logs/core3.log"
LOG="$ROOT/Logs/restart-with-notice.log"
CANCEL="$ROOT/Logs/restart.cancel"
LOCK="${XDG_RUNTIME_DIR:-/tmp}/core3-restart.lock"
CLIENT_DIR="$HOME/Games/SWGemu/SWGEmu"
LAUNCHER_DIR="$HOME/Projects/project-holocron-launcher"

BUILD=0; APPLY_TRE=0; SHUTDOWN_ONLY=0; DRY=0
for arg in "$@"; do
  case "$arg" in
    --build) BUILD=1 ;;
    --apply-tre) APPLY_TRE=1 ;;
    --shutdown-only) SHUTDOWN_ONLY=1 ;;
    --dry-run) DRY=1 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

mkdir -p "$(dirname "$LOG")"
log() { echo "$(date '+%F %T') $*" | tee -a "$LOG"; }

exec 9>"$LOCK"
if ! flock -n 9; then
  echo "Another restart_with_notice.sh is already running." >&2
  exit 1
fi

WHAT="restart"
[ "$SHUTDOWN_ONLY" = 1 ] && WHAT="shutdown"
[ "$BUILD" = 1 ] && [ "$SHUTDOWN_ONLY" = 0 ] && WHAT="restart for an update"

broadcast() {
  if [ "$DRY" = 1 ]; then
    log "[dry-run] broadcast: $*"
    return
  fi
  if [ -p "$PIPE" ] && systemctl --user is-active --quiet core3; then
    echo "broadcast $*" >"$PIPE"
    log "broadcast: $*"
  else
    log "core3 is not running, could not broadcast: $*"
  fi
}

# core3 ignores the first SIGINT ("Ctrl+C ignored. Press it again within 5 seconds to stop the server."), and systemd sends
# only one, so a plain `systemctl stop` leaves the server running. Start the stop, send a second SIGINT two seconds later,
# and while the log shows no sign of the shutdown starting, send another pair every 30 seconds.
stop_core3() {
  local mark tries=0
  mark=$(wc -l <"$CORE_LOG" 2>/dev/null || echo 0)
  systemctl --user stop core3 &
  local stop_pid=$!
  sleep 2
  systemctl --user kill -s INT --kill-whom=main core3 2>/dev/null
  while kill -0 "$stop_pid" 2>/dev/null; do
    sleep 5
    if kill -0 "$stop_pid" 2>/dev/null && ! tail -n +"$((mark + 1))" "$CORE_LOG" 2>/dev/null | grep -q 'clearing zone\|Shutting down'; then
      tries=$((tries + 1))
      if [ $((tries % 6)) = 0 ] && [ "$tries" -le 30 ]; then
        log "core3 has not started shutting down; sending another interrupt pair"
        systemctl --user kill -s INT --kill-whom=main core3 2>/dev/null
        sleep 2
        systemctl --user kill -s INT --kill-whom=main core3 2>/dev/null
      fi
    fi
  done
  wait "$stop_pid" 2>/dev/null
}

# Sleep in one-second steps so a cancel takes effect within a second. Dry runs go 60x faster.
wait_for() {
  local seconds=$1 step=1
  [ "$DRY" = 1 ] && seconds=$(( (seconds + 59) / 60 ))
  for ((i = 0; i < seconds; i++)); do
    if [ -e "$CANCEL" ]; then
      rm -f "$CANCEL"
      broadcast "The server $WHAT has been cancelled. Carry on!"
      log "cancelled"
      exit 0
    fi
    sleep "$step"
  done
}

if [ "$DRY" = 0 ] && ! systemctl --user is-active --quiet core3; then
  log "core3.service is not running; nothing to give notice for."
  exit 1
fi
rm -f "$CANCEL"
log "starting: $WHAT (build=$BUILD apply-tre=$APPLY_TRE shutdown-only=$SHUTDOWN_ONLY dry-run=$DRY)"

broadcast "Server $WHAT in 10 minutes. Please finish up and find a safe place to log out."
wait_for 300
broadcast "Server $WHAT in 5 minutes."
wait_for 180
broadcast "Server $WHAT in 2 minutes."
wait_for 60
broadcast "Server $WHAT in 60 seconds."
wait_for 45
for n in $(seq 15 -1 2); do
  broadcast "Server $WHAT in $n..."
  wait_for 1
done
broadcast "Server $WHAT in 1... The server is shutting down now. See you soon!"
[ "$DRY" = 1 ] || sleep 1

# Clean stop: systemd sends SIGINT and waits for core3's final save (TimeoutStopSec in core3.service).
if [ "$DRY" = 1 ]; then
  log "[dry-run] systemctl --user stop core3"
else
  log "stopping core3 (clean save and exit)..."
  stop_core3
  log "core3 stopped: $(systemctl --user is-active core3)"
fi

if [ "$APPLY_TRE" = 1 ]; then
  shopt -s nullglob
  pending=("$ROOT"/TRE/*.tre.pending)
  if [ ${#pending[@]} = 0 ]; then
    log "no TRE/*.tre.pending archives to install"
  fi
  for p in "${pending[@]}"; do
    tre="${p%.pending}"
    name="$(basename "$tre")"
    # The checker recognises archives by their .tre name, so verify through a temporary .tre link.
    check="$(mktemp -u "${XDG_RUNTIME_DIR:-/tmp}/verify-XXXXXX.tre")"
    ln -s "$p" "$check"
    if ! python3 "$ROOT/tools/lock_fs_skill_points.py" verify "$check" >>"$LOG" 2>&1; then
      rm -f "$check"
      log "NOT installing $name: Force Sensitive skills cost points in it, or it could not be checked (see $LOG)"
      continue
    fi
    rm -f "$check"
    if [ "$DRY" = 1 ]; then
      log "[dry-run] would install $name"
      continue
    fi
    mv "$p" "$tre"
    log "installed $name ($(sha256sum "$tre" | cut -c1-16))"
    if [ "$name" = "holocron3.tre" ]; then
      cp "$tre" "$CLIENT_DIR/holocron3.tre.new" && mv "$CLIENT_DIR/holocron3.tre.new" "$CLIENT_DIR/holocron3.tre"
      ( cd "$LAUNCHER_DIR" && node scripts/generate-manifest.js "$CLIENT_DIR" ) >>"$LOG" 2>&1 \
        && log "client $name and manifest updated" || log "manifest regeneration FAILED - check $LOG"
    fi
  done
fi

if [ "$BUILD" = 1 ]; then
  if [ "$DRY" = 1 ]; then
    log "[dry-run] make -C MMOCoreORB/build/unix core3"
  else
    log "building core3..."
    if make -C "$ROOT/MMOCoreORB/build/unix" -j"$(nproc)" core3 >>"$LOG" 2>&1; then
      log "build ok ($(ls -l --time-style=+%F_%T "$ROOT/MMOCoreORB/bin/core3" | awk '{print $6}'))"
    else
      log "BUILD FAILED - restarting on the existing core3 binary; see $LOG"
    fi
  fi
fi

if [ "$SHUTDOWN_ONLY" = 1 ]; then
  log "shutdown only: leaving core3 stopped"
  exit 0
fi

if [ "$DRY" = 1 ]; then
  log "[dry-run] systemctl --user start core3, then wait for READY"
  log "dry run finished"
  exit 0
fi

ready_before=$(grep -c '^READY' "$CORE_LOG" 2>/dev/null || echo 0)
systemctl --user reset-failed core3 2>/dev/null
systemctl --user start core3
log "core3 starting under the watchdog..."
for ((i = 0; i < 600; i++)); do
  if [ "$(grep -c '^READY' "$CORE_LOG" 2>/dev/null || echo 0)" -gt "$ready_before" ]; then
    log "core3 is READY"
    exit 0
  fi
  if ! systemctl --user is-active --quiet core3; then
    log "core3 is not running after start - check $CORE_LOG and core3-crashes.log"
    exit 1
  fi
  sleep 1
done
log "core3 did not report READY within 10 minutes - check $CORE_LOG"
exit 1
