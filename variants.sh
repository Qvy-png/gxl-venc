#!/bin/bash
# Try a list of probe param combos; report which survive.
K=/home/qvy/Code/gxl-venc/deploy_key
B=qvy@192.168.1.174
LOG=/home/qvy/Code/gxl-venc/variants.log
: > $LOG
wait_board(){ local n=0; while [ $n -lt $1 ]; do ssh -o BatchMode=yes -o ConnectTimeout=4 -i $K $B true 2>/dev/null && return 0; sleep 10; n=$((n+10)); done; return 1; }
for ARGS in "$@"; do
  wait_board 150 || { echo "NO-BOARD before [$ARGS]" | tee -a $LOG; exit 1; }
  scp -q -o BatchMode=yes -i $K /home/qvy/Code/gxl-venc/probe/hcodec_probe.ko $B:/tmp/
  RES=$(timeout 25 ssh -o BatchMode=yes -i $K $B "echo q | sudo -S bash -c 'rmmod hcodec_probe 2>/dev/null; insmod /tmp/hcodec_probe.ko $ARGS; echo RC=\$?'" 2>/dev/null)
  sleep 2
  OUT=$(ssh -o BatchMode=yes -o ConnectTimeout=5 -i $K $B "echo q | sudo -S dmesg | grep hcodec-probe | tail -6" 2>/dev/null)
  if [ -n "$OUT" ]; then
    echo "[$ARGS] SURVIVED :: $(echo "$OUT" | tr '\n' '~')" | tee -a $LOG
    ssh -o BatchMode=yes -i $K $B "echo q | sudo -S reboot" >/dev/null 2>&1; sleep 25
  elif [ -z "$RES" ]; then
    echo "[$ARGS] HUNG (no dmesg, ssh timeout)" | tee -a $LOG
    wait_board 180 || { echo "NO-RECOVERY" | tee -a $LOG; exit 1; }
  else
    echo "[$ARGS] FAIL-QUIET: $RES" | tee -a $LOG
  fi
done
echo "VARIANTS COMPLETE" | tee -a $LOG
