#!/bin/bash
# Run this ON THIS DEV MACHINE to push the Live client asset tree (TRE files
# etc.) and a built launcher self-update to the live server (Project-Holocron,
# 192.168.1.178), over the "holocron" SSH alias already set up in
# ~/.ssh/config (see Website/serversetup.htm Part 1, now in the
# project-holocron-website repo).
#
# The launcher (~/Projects/project-holocron-launcher) and the website
# (~/Projects/project-holocron-website) are their own separate git repos as
# of 2026-11-29, not part of this one - push/pull those the normal git way
# on whichever machine you're editing them on. This script only handles the
# Live game client's asset tree, which still isn't tracked in any repo (see
# .gitignore: TRE/) - there's no git equivalent for that.
#
# Run this AFTER:
#   - deploying any new TRE archives locally via tools/deploy_pending_tre.sh,
#     if you're shipping new client assets
#   - publishing the launcher update itself from
#     ~/Projects/project-holocron-launcher with `npm run publish-live --
#     --expect <sha256>`, if you're shipping one. This script no longer copies
#     LauncherUpdate/ itself: that bypassed the hash pin and live-byte check.
#
# Then run tools/deploy_live_pull.sh ON the live machine (ssh holocron) to
# pick up any source/code changes pushed to git for MMOCoreORB (this repo
# only - the launcher and website repos aren't wired into it).
#
# What this does NOT touch: the world database, MMOCoreORB/bin/conf/config.lua,
# player profiles, crash dumps, logs, and the Test folder (Test only ever
# runs on this machine, never on the live one).
set -euo pipefail
HOST=holocron

echo "==> Checking SSH access to $HOST..."
if ! ssh -o ConnectTimeout=5 -o BatchMode=yes "$HOST" true; then
  echo "Could not reach $HOST over SSH. Check ~/.ssh/config and that the live machine is up." >&2
  exit 1
fi

echo "==> Live client assets (TRE files, launcher-config.json, etc.)..."
# --delete mirrors removals too (e.g. a retired TRE archive), but the
# excludes below are protected from --delete as well, not just skipped on
# the way in - rsync never deletes anything matching an --exclude.
#   TestServer/     - Test's own client copy, never hosted on the live machine
#   LauncherUpdate/ - handled by its own step below (version.json + installer)
#   profiles/       - per-player save data; this machine's own dev/test
#                     profiles must never overwrite real players' saves
#   *.mdmp, ui.log  - crash dumps / client logs, meaningless to carry over
rsync -aHP --delete \
  --exclude 'TestServer/' \
  --exclude 'LauncherUpdate/' \
  --exclude 'profiles/' \
  --exclude '*.mdmp' \
  --exclude 'ui.log' \
  "$HOME/Games/SWGemu/SWGEmu/" "$HOST:~/Games/SWGemu/SWGEmu/"

echo "==> Launcher self-update (installer + version.json)..."
# Deliberately not rsynced here. The launcher's own one-command publisher
# stages the just-built installer, checks --expect, pushes it and confirms the
# public bytes; a bare rsync of this folder skips all three checks.
echo "    Run: (cd ~/Projects/project-holocron-launcher && npm run publish-live -- --expect <sha256>)"

echo "==> Regenerating the live client's manifest.json on the live machine..."
ssh "$HOST" 'node ~/Projects/project-holocron-launcher/scripts/generate-manifest.js ~/Games/SWGemu/SWGEmu'

echo
echo "Done. If you also pushed commits to git, run tools/deploy_live_pull.sh"
echo "ON the live machine (ssh holocron) to pull and apply them."
