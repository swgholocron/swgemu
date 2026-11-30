#!/bin/bash
# Run this ON THE LIVE MACHINE (Project-Holocron, 192.168.1.178) to pull and
# apply source changes pushed to git from the dev machine. It is tracked in
# git itself, so the very first time it's needed, pull it the normal way
# (`cd ~/Projects/swgemu && git pull`) - after that you can just run it.
#
# This handles MMOCoreORB (the game server) only - everything tracked in
# THIS repo. The launcher (~/Projects/project-holocron-launcher) and the
# website (~/Projects/project-holocron-website) are their own separate repos
# as of 2026-11-29; pull/restart those independently (see
# project-holocron-launcher/deploy_live_pull.sh for patch-server.js). The
# Live client's TRE asset tree still isn't tracked in any repo (see
# .gitignore) and is pushed separately from the dev machine via
# tools/deploy_to_live.sh - run that one FIRST if this deploy includes new
# client assets, since this script never touches them.
#
# What this does:
#   1. Fast-forwards this checkout to origin/<current branch>. Refuses (via
#      plain `git merge --ff-only`) if there are uncommitted local changes
#      or the history has diverged - it only ever moves forward, never
#      resets or discards anything.
#   2. Refuses to continue if Skill.h no longer forces Force Sensitive
#      skills to cost 0 skill points - standing rule, ask the owner first
#      if this is intentional (see tools/lock_fs_skill_points.py for the
#      equivalent check on built client archives).
#   3. Rebuilds core3 ONLY if C++ source or CMake files actually changed -
#      a full MMOCoreORB rebuild is slow, and most deploys are Lua/script/
#      config changes that don't need one.
#   4. If core3 is currently running AND something that affects a running
#      server changed (source, bin/scripts, or bin/conf), stops it cleanly
#      (SIGINT - the same as pressing Ctrl+C - and waits for the real
#      save-and-exit before restarting it). If core3 isn't running, it's
#      left stopped - this script never starts a server the operator
#      deliberately took down.
set -euo pipefail
cd "$HOME/Projects/swgemu"

if [ -n "$(git status --porcelain)" ]; then
  echo "Refusing to pull: this checkout has local changes (git status --porcelain is non-empty)." >&2
  echo "Commit, stash, or discard them first." >&2
  exit 1
fi

BRANCH=$(git rev-parse --abbrev-ref HEAD)
BEFORE=$(git rev-parse HEAD)
echo "==> Fetching origin/$BRANCH..."
git fetch origin "$BRANCH"
git merge --ff-only "origin/$BRANCH"
AFTER=$(git rev-parse HEAD)

if [ "$BEFORE" = "$AFTER" ]; then
  echo "Already up to date ($BEFORE)."
  exit 0
fi

CHANGED=$(git diff --name-only "$BEFORE" "$AFTER")
echo "==> Updated $BEFORE -> $AFTER:"
echo "$CHANGED" | sed 's/^/    /'

SKILL_H="MMOCoreORB/src/server/zone/objects/creature/variables/Skill.h"
if ! grep -A2 'beginsWith("force_sensitive")' "$SKILL_H" | grep -q 'pointsRequired = 0'; then
  echo "Refusing to continue: $SKILL_H no longer forces Force Sensitive skills to cost 0 points." >&2
  echo "This is a standing rule set by the server owner - if the change is intentional, deploy it manually." >&2
  exit 1
fi

NEEDS_REBUILD=0
echo "$CHANGED" | grep -qE '^MMOCoreORB/(src|cmake)/|^MMOCoreORB/CMakeLists\.txt$' && NEEDS_REBUILD=1

NEEDS_RESTART=0
echo "$CHANGED" | grep -qE '^MMOCoreORB/(src|bin/scripts|bin/conf)/' && NEEDS_RESTART=1
[ "$NEEDS_REBUILD" = 1 ] && NEEDS_RESTART=1

if [ "$NEEDS_REBUILD" = 1 ]; then
  echo "==> C++ source changed - rebuilding core3 (this can take a while)..."
  ( cd MMOCoreORB && make -j"$(nproc)" )
fi

if [ "$NEEDS_RESTART" = 1 ]; then
  if systemctl --user is-active --quiet core3; then
    # Installed via tools/core3-service/install.sh: restart through systemd so the crash watchdog keeps covering it.
    # stop = SIGINT + wait for save+exit.
    echo "==> core3.service is running and needs a restart - stopping cleanly (save+exit) and starting again..."
    systemctl --user restart core3
    echo "    core3 restarting - watch $HOME/Projects/swgemu/Logs/core3.log for load progress."
  elif pgrep -x core3 >/dev/null; then
    echo "==> core3 is running and needs a restart to pick this up."
    echo "==> Stopping cleanly (SIGINT, waiting for save+exit)..."
    pkill -INT -x core3
    while pgrep -x core3 >/dev/null; do sleep 2; done
    echo "    stopped."
    echo "==> Starting core3..."
    (
      cd "$HOME/Projects/swgemu/MMOCoreORB/bin"
      nohup ./core3 >>"$HOME/Projects/swgemu/Logs/core3.log" 2>&1 &
      disown
    )
    echo "    core3 restarting in the background - watch $HOME/Projects/swgemu/Logs/core3.log for load progress."
  else
    echo "==> core3 isn't currently running - code is updated, start it yourself when ready."
  fi
else
  echo "==> No server-affecting changes - nothing to restart."
fi

echo "Done."
