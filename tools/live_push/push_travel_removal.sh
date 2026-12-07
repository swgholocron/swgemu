#!/bin/bash
# Removes the Holocron Travel Service from the Live server. Run this from the Test computer (this one) as yourself.
# Needs ssh/rsync access to the Live computer. Edit the three settings below, then run:
#   bash tools/live_push/push_travel_removal.sh          # dry run: shows what would change, touches nothing
#   bash tools/live_push/push_travel_removal.sh --go     # does it
# After it finishes, rebuild core3 on the Live computer and restart it (the terminal template and the travel
# handler are C++/Lua startup data).
set -e

LIVE_USER="CHANGE_ME"                         # login on the Live computer
LIVE_HOST="192.168.1.178"                     # Project-Holocron
LIVE_ROOT="/CHANGE/ME/swgemu/MMOCoreORB"      # the Live copy of this repo's MMOCoreORB folder

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="$ROOT/MMOCoreORB"
REMOTE="$LIVE_USER@$LIVE_HOST"
PATCH="$ROOT/tools/live_push/remove_travel_terminal_SuiManager.patch"

if [ "$LIVE_USER" = "CHANGE_ME" ] || [[ "$LIVE_ROOT" == *CHANGE* ]]; then echo "Edit LIVE_USER and LIVE_ROOT in this script first."; exit 1; fi

RSYNC="rsync -avh --itemize-changes"
[ "$1" = "--go" ] || RSYNC="$RSYNC --dry-run"
[ "$1" = "--go" ] && echo "LIVE RUN" || echo "DRY RUN (nothing is changed; pass --go to apply)"

# 1. The two Lua files that lost a line each (rsync copies only these exact files).
$RSYNC "$SRC/bin/scripts/managers/planet/planet_manager.lua" "$REMOTE:$LIVE_ROOT/bin/scripts/managers/planet/"
$RSYNC "$SRC/bin/scripts/object/tangible/terminal/serverobjects.lua" "$REMOTE:$LIVE_ROOT/bin/scripts/object/tangible/terminal/"

if [ "$1" = "--go" ]; then
  # 2. Delete the terminal template, and apply just the travel-removal hunk of SuiManager.cpp.
  ssh "$REMOTE" "rm -f '$LIVE_ROOT/bin/scripts/object/tangible/terminal/terminal_holocron_travel.lua'"
  scp "$PATCH" "$REMOTE:/tmp/remove_travel_terminal_SuiManager.patch"
  ssh "$REMOTE" "cd '$LIVE_ROOT/..' && patch -p1 --forward < /tmp/remove_travel_terminal_SuiManager.patch && rm /tmp/remove_travel_terminal_SuiManager.patch"
  echo "Done. Rebuild core3 on the Live computer and restart it."
else
  echo "Would also: delete terminal_holocron_travel.lua on Live, and apply the SuiManager.cpp patch there."
fi
