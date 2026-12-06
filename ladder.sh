#!/bin/bash
# HCODEC power-on step ladder: find which step bus-hangs the board.
K=/home/qvy/Code/gxl-venc/deploy_key
B=qvy@192.168.1.174
LOG=/home/qvy/Code/gxl-venc/ladder.log
: > $LOG

rbash() {  # run script text on board as root (password piped to sudo, remote-side)
  ssh -o BatchMode=yes -o ConnectTimeout=6 -i $K $B \
    "echo q | sudo -S bash -c '$1'" 2>/dev/null
}

ensure_ko() {  # re-push the module after every reboot (tmpfs wipes /tmp)
  if ! rbash 'test -f /tmp/hcodec_probe.ko' >/dev/null 2>&1 || \
     [ "$(rbash 'md5sum /tmp/hcodec_probe.ko | cut -d" " -f1')" != "$KO_MD5" ]; then
    scp -q -o BatchMode=yes -i $K /home/qvy/Code/gxl-venc/probe/hcodec_probe.ko $B:/tmp/
  fi
}
KO_MD5=$(md5sum /home/qvy/Code/gxl-venc/probe/hcodec_probe.ko | cut -d' ' -f1)

wait_board() {  # $1 = max seconds
  local n=0
  while [ $n -lt $1 ]; do
    if ssh -o BatchMode=yes -o ConnectTimeout=4 -i $K $B true 2>/dev/null; then return 0; fi
    sleep 10; n=$((n+10))
  done
  return 1
}

for STEP in 1 2 3 4 5 6 0; do
  [ "$STEP" = 0 ] && ARG="do_init=1" || ARG="do_init=1 stop_at=$STEP"
  LABEL="stop_at=$STEP"
  if ! wait_board 150; then echo "$LABEL NO-BOARD" | tee -a $LOG; exit 1; fi
  ensure_ko
  RES=$(timeout 25 ssh -o BatchMode=yes -o ConnectTimeout=6 -i $K $B "echo q | sudo -S bash -c 'rmmod hcodec_probe >/dev/null 2>&1; insmod /tmp/hcodec_probe.ko $ARG; echo RC=\$?'" 2>/dev/null)
  if [ -z "$RES" ]; then echo "$LABEL HUNG (insmod ssh never returned)" | tee -a $LOG; wait_board 180 || { echo "$LABEL NO-RECOVERY" | tee -a $LOG; exit 1; }; continue; fi
  sleep 2
  OUT=$(rbash 'dmesg | grep hcodec-probe')
  if [ -z "$OUT" ]; then
    if echo "$RES" | grep -q 'RC=0'; then
      echo "$LABEL HUNG (probe printed nothing, insmod rc0 -> bus hang)" | tee -a $LOG
    else
      echo "$LABEL LOAD-FAIL: $RES" | tee -a $LOG
      sleep 2; continue
    fi
    wait_board 180 || { echo "$LABEL NO-RECOVERY" | tee -a $LOG; exit 1; }
  else
    LAST=$(echo "$OUT" | grep -E 'step|first-read|post-init|done|MFDIN' | tail -5 | tr '\n' '~')
    echo "$LABEL SURVIVED :: $LAST" | tee -a $LOG
    rbash 'reboot' >/dev/null
    sleep 25
  fi
done
echo "LADDER COMPLETE" | tee -a $LOG
