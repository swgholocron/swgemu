#!/bin/bash
# Deploys the archives waiting in TRE/pending/ (built by tools/tre_tool.py and tools/build_client_tre.py):
#   holocron_server.tre -> TRE/holocron.tre                       (what the server reads)
#   holocron2_server.tre -> TRE/holocron2.tre                     (server copy only; the client keeps its own)
#   holocron_client.tre -> the game client folders (what players download)
#   holocron3.tre -> TRE/holocron3.tre and the local game client folders (Crafting Guild test archive, built by
#                    tools/crafters_guild.py; clients load it through their user.cfg, which this leaves alone)
# Every client archive it installs is also copied to the TestServer folder on the Live box (Project-Holocron), so testers
# downloading the Test client from there get it too; the Live client folder on that box is never touched.
# Always regenerates both client manifest.json files at the end, win or no-op - run this even with nothing in
# TRE/pending/ after hand-editing any tracked client file (e.g. holocron_user.cfg) to push the update out.
# Refuses to run while the server is open: replacing a .tre under a running process crashes it.
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# The server must be closed only when a server archive is being installed; a client-only deploy can happen any time.
if { [ -f TRE/pending/holocron_server.tre ] || [ -f TRE/pending/holocron2_server.tre ] || { [ -f TRE/pending/holocron3.tre ] && [ -f TRE/holocron3.tre ]; }; } && pgrep -x core3 >/dev/null; then echo "Stop the server (core3) first."; exit 1; fi
# The local game install is only used for TRE management and is never run, so an open client does not block a deploy.
cd "$ROOT"
# Client archives installed by this run, for the copy to the Live box's TestServer folder at the end.
TEST_CLIENT_FILES=()
# Standing rule: Force Sensitive skills cost 0 skill points. Refuse to deploy an archive that says otherwise.
for f in TRE/pending/holocron_server.tre TRE/pending/holocron_client.tre TRE/pending/holocron3.tre; do
  [ -f "$f" ] && { python3 tools/lock_fs_skill_points.py verify "$f" || { echo "Not deploying: $f gives Force Sensitive skills a point cost."; exit 1; }; }
  # The Grey Jedi boxes must keep the reworked layout (no duplicate abilities); a stock or older skills table undoes it.
  [ -f "$f" ] && { python3 tools/grey_jedi_layout.py verify "$f" || { echo "Not deploying: $f has the old Grey Jedi skill box layout (see tools/grey_jedi_layout.py)."; exit 1; }; }
done
# Every species/profession starting layout must sit inside its stat migration limits, or players get stuck in the
# stat migration window. Checks the tables as they will be after this deploy.
python3 tools/attribute_limits.py verify || { echo "Not deploying: stat migration limits don't fit the starting stats (run tools/attribute_limits.py fix)."; exit 1; }
[ -f TRE/pending/holocron_server.tre ] && cp TRE/pending/holocron_server.tre TRE/holocron.tre.new && mv TRE/holocron.tre.new TRE/holocron.tre && echo "server archive deployed"
[ -f TRE/pending/holocron2_server.tre ] && cp TRE/pending/holocron2_server.tre TRE/holocron2.tre.new && mv TRE/holocron2.tre.new TRE/holocron2.tre && echo "server holocron2 archive deployed"
if [ -f TRE/pending/holocron_client.tre ]; then
  C="$HOME/Games/SWGemu/SWGEmu"; W="$HOME/.wine/drive_c/Program Files/Project Holocron Launcher/swgemu/TestServer"
  for d in "$C" "$C/TestServer" "$W"; do cp TRE/pending/holocron_client.tre "$d/holocron.tre.new" && mv "$d/holocron.tre.new" "$d/holocron.tre"; done
  TEST_CLIENT_FILES+=(holocron.tre)
  echo "client archive deployed"
fi
if [ -f TRE/pending/holocron3.tre ]; then
  cp TRE/pending/holocron3.tre TRE/holocron3.tre.new && mv TRE/holocron3.tre.new TRE/holocron3.tre
  C="$HOME/Games/SWGemu/SWGEmu"; W="$HOME/.wine/drive_c/Program Files/Project Holocron Launcher/swgemu/TestServer"
  for d in "$C" "$C/TestServer" "$W"; do
    cp TRE/pending/holocron3.tre "$d/holocron3.tre.new" && mv "$d/holocron3.tre.new" "$d/holocron3.tre"
    grep -q "holocron3.tre" "$d/user.cfg" 2>/dev/null || printf '\n[SharedFile]\n\tmaxSearchPriority=28\n\tsearchTree_00_27=holocron3.tre\n' >> "$d/user.cfg"
  done
  TEST_CLIENT_FILES+=(holocron3.tre)
  echo "holocron3 deployed (server + local clients via user.cfg)"
fi
rm -f TRE/pending/holocron_server.tre TRE/pending/holocron_client.tre TRE/pending/holocron2_server.tre TRE/pending/holocron3.tre

# Always regenerate both client manifests, not just after a TRE deploy - a
# hand-edited tracked file (e.g. holocron_user.cfg) left the manifest stale
# before with no deploy action to catch it. Run this script (even with
# nothing in TRE/pending/) any time such a file changes, to push the update
# out - the launcher re-fetches its manifest on every check as of v1.0.28,
# so this reaches players on their very next status check, not just on a
# fresh install.
echo "regenerating client manifests..."
node "$HOME/Projects/project-holocron-launcher/scripts/generate-manifest.js" "$HOME/Games/SWGemu/SWGEmu"
node "$HOME/Projects/project-holocron-launcher/scripts/generate-manifest.js" "$HOME/Games/SWGemu/SWGEmu/TestServer"

# Testers download the Test client from the Live box too: copy each client archive installed above into its TestServer
# folder (only those files - this PC's disk has had corrupt reads, so the rest of the folder is not mirrored), check it
# arrived intact, and regenerate that folder's manifest so launchers pick it up.
if [ ${#TEST_CLIENT_FILES[@]} -gt 0 ]; then
  LIVE_TEST='~/Games/SWGemu/SWGEmu/TestServer'
  echo "copying ${TEST_CLIENT_FILES[*]} to the Live box's TestServer folder..."
  for f in "${TEST_CLIENT_FILES[@]}"; do
    LOCAL_SUM=$(sha256sum "$HOME/Games/SWGemu/SWGEmu/TestServer/$f" | cut -d' ' -f1)
    if scp -q "$HOME/Games/SWGemu/SWGEmu/TestServer/$f" "holocron:$LIVE_TEST/$f.new" \
        && [ "$(ssh holocron "sha256sum $LIVE_TEST/$f.new" | cut -d' ' -f1)" = "$LOCAL_SUM" ] \
        && ssh holocron "mv $LIVE_TEST/$f.new $LIVE_TEST/$f"; then
      echo "  $f copied"
    else
      echo "WARNING: $f did not reach the Live box's TestServer folder intact - copy it by hand."
    fi
  done
  ssh holocron "node ~/Projects/project-holocron-launcher/scripts/generate-manifest.js $LIVE_TEST" \
    || echo "WARNING: could not regenerate the Live box's TestServer manifest."
fi
