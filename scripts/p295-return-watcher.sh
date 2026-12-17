#!/bin/bash
# board-D-return-watcher.sh — HOST-side (workstation) first-responder.
# The board has been hard-hung since 01:08 and needs a physical power cycle;
# the next scheduled job entry can be up to 20 min after the user replugs it. This
# watcher polls SSH liveness every 30 s; the moment the board answers it runs
# scripts/recover-verify.sh end-to-end (arm watchdog -> stage ko -> insmod ->
# confirm-1080 -> persist 1200 MHz derate), logs the verdict to the live
# journal and exits. flock-guarded so a concurrent scheduled job entry cannot double-run
# recovery. TTL 24 h, single success exit, safe to leave running.
set -u
BOARD=board-D-wifi
KEY=~/Code/gxl-venc/deploy_key
SSHOPT="-i $KEY -o BatchMode=yes -o ConnectTimeout=6 -o StrictHostKeyChecking=no"
REPO=~/Code/gxl-venc
JLOG=~/journals/enc.log
WLOG=~/journals/board-D-return-watcher.log
LOCK=/tmp/board-D-recover.lock
DEADLINE=$(( $(date +%s) + 24*3600 ))

echo "$(date '+%F %T') watcher started (pid $$, TTL 24h)" >> "$WLOG"
while [ "$(date +%s)" -lt "$DEADLINE" ]; do
    if timeout 10 ssh $SSHOPT root@$BOARD 'echo ALIVE' 2>/dev/null | grep -q ALIVE; then
        echo "$(date '+%F %T') BOARD BACK — running recover-verify.sh" >> "$WLOG"
        echo "$(date +%H:%M) board-D RETURN WATCHER: board back online — auto-running recover-verify (watchdog arm + ko + confirm-1080 + derate)" >> "$JLOG"
        # settle: let userspace/network fully come up before the battery of ssh calls
        sleep 20
        # recover-verify.sh self-guards with flock /tmp/board-D-recover.lock
        bash "$REPO/scripts/recover-verify.sh" >> "$WLOG" 2>&1
        RC=$?
        VERDICT=$(grep -E 'RECOVER-(PASS|FAIL)|CONFIRM' "$WLOG" | tail -3 | tr '\n' ' | ')
        echo "$(date '+%F %T') recover-verify rc=$RC verdict: $VERDICT" >> "$WLOG"
        echo "$(date +%H:%M) board-D recover-verify done rc=$RC: ${VERDICT:-see board-D-return-watcher.log}" >> "$JLOG"
        exit "$RC"
    fi
    sleep 30
done
echo "$(date '+%F %T') TTL expired, board never returned" >> "$WLOG"
exit 2
