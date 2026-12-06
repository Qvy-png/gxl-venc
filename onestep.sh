#!/bin/bash
# One instrumented probe run: capture the LAST probe line before the hang.
K=/home/qvy/Code/gxl-venc/deploy_key
B=qvy@192.168.1.174
STEP=${1:-1}
ssh -o BatchMode=yes -i $K $B "echo q | sudo -S -v" 2>/dev/null   # cache sudo creds
ssh -o BatchMode=yes -i $K $B "sudo -n rmmod hcodec_probe >/dev/null 2>&1; sudo -n insmod /tmp/hcodec_probe.ko do_init=1 stop_at=$STEP" 2>/dev/null
echo "insmod issued (stop_at=$STEP)"
for i in $(seq 1 16); do
  sleep 4
  LAST=$(ssh -o BatchMode=yes -o ConnectTimeout=3 -i $K $B "sudo -n dmesg | grep hcodec-probe | tail -3" 2>/dev/null)
  if [ -z "$LAST" ]; then echo "t=$((i*4))s BOARD-DIED"; exit 0; fi
  echo "t=$((i*4))s: $(echo "$LAST" | tr '\n' '~')"
  echo "$LAST" | grep -q 'done\|skipped' && exit 0
done
