#!/bin/bash
# ExecStopPost for core3.service: records every unclean exit in
# ~/Projects/swgemu/Logs/core3-crashes.log. systemd sets SERVICE_RESULT,
# EXIT_CODE and EXIT_STATUS for this hook.
[ "${SERVICE_RESULT:-success}" = "success" ] && exit 0

LOG="$HOME/Projects/swgemu/Logs/core3-crashes.log"
mkdir -p "$(dirname "$LOG")"
echo "$(date '+%F %T') core3 died: result=$SERVICE_RESULT $EXIT_CODE=$EXIT_STATUS (restarting unless stopped/crash-looping; coredumpctl list core3 for the dump)" >>"$LOG"
exit 0
