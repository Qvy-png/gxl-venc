#!/bin/bash
# recover-verify.sh — HOST-side (fatbird) one-shot for the tick after a physical
# power cycle of aml-rouge-p295. Runs the full ROADMAP next-step checklist:
# liveness -> uptime verify -> re-stage ko+scripts (tmpfs wiped) -> insmod ->
# confirm-1080 baseline repro -> derate CPU to 1200 (fleet clock policy) -> dmesg.
# Every board touch is timeout-wrapped; aborts early with a clear verdict line.
set -u
# self-guard: only one recovery run at a time (cron tick vs return-watcher).
# Lock is held on fd 9 for the whole script; a fresh open in a concurrent
# invocation fails flock -n => early exit with a clear verdict line.
exec 9>/tmp/p295-recover.lock
flock -n 9 || { echo "RECOVER-FAIL: another recover-verify run holds the lock"; exit 1; }
BOARD=192.168.1.178
KEY=/home/qvy/Code/gxl-venc/deploy_key
KO=/home/qvy/Code/gxl-venc/venc-h264-gxl/amvenc_avc_gxl.ko
KO_MD5=429fbbad07116355167ad2bfc789fc20
SSHOPT="-i $KEY -o BatchMode=yes -o ConnectTimeout=8 -o StrictHostKeyChecking=no"
SB() { # SB <timeout_s> <board-cmd>   (sudo seeded top-level; never inside $())
  local t=$1; shift
  timeout "$t" ssh $SSHOPT qvy@$BOARD "echo q | sudo -S -p '' bash -c '$1'" 2>&1
}
FAIL() { echo "RECOVER-FAIL: $1"; exit 1; }

# 1. liveness (retry once per loop protocol)
for i in 1 2; do
  timeout 10 ssh $SSHOPT qvy@$BOARD 'echo ALIVE' 2>/dev/null | grep -q ALIVE && break
  [ "$i" = 2 ] && FAIL "board unreachable on $BOARD after retry (still hung?)"
  sleep 10
done

# 2. verify boot landed: uptime must be small (fresh boot after power cycle)
echo "uptime: $(timeout 15 ssh $SSHOPT qvy@$BOARD 'uptime -p' 2>&1)"

# 3. re-stage ko + scripts (board /tmp is tmpfs — wiped by the cycle)
md5sum "$KO" | grep -q "^$KO_MD5" || FAIL "local ko md5 mismatch"
timeout 30 scp -i "$KEY" -o BatchMode=yes -o ConnectTimeout=8 -q \
  "$KO" /home/qvy/Code/gxl-venc/scripts/confirm-1080.sh \
  /home/qvy/Code/gxl-venc/scripts/derate-cpu.sh \
  /home/qvy/Code/gxl-venc/scripts/persist-derate.sh \
  /home/qvy/Code/gxl-venc/scripts/persist-watchdog.sh qvy@$BOARD:/tmp/ \
  || FAIL "scp re-stage failed"
SB 20 "md5sum /tmp/amvenc_avc_gxl.ko | grep -q '^$KO_MD5' && echo STAGE-OK" | grep -q STAGE-OK \
  || FAIL "ko md5 mismatch on board"

# 3.5 arm + persist the HW watchdog BEFORE any risky step (xtal-clocked =>
# survives CPU-domain stalls; proven UNARMED at all 4 hang events — this
# closes the self-recovery gap for the whole run and all future boots)
OUT=$(SB 30 "bash /tmp/persist-watchdog.sh" 2>&1); echo "$OUT"
echo "$OUT" | grep -qE 'WATCHDOG-OK|WATCHDOG-PERSIST-PASS' \
  || echo "WARN: watchdog not armed — a hang this run needs physical recovery"

# 4. insmod (HW watchdog armed/persisted in step 3.5 — no manual feeder; systemd PID1 owns /dev/watchdog0)
SB 30 "lsmod | grep -q amvenc_avc_gxl && echo ALREADY-LOADED || { insmod /tmp/amvenc_avc_gxl.ko && echo INSMOD-OK; }" \
  | grep -qE 'INSMOD-OK|ALREADY-LOADED' || FAIL "insmod failed (or board hung on load)"
sleep 3
SB 20 "test -c /dev/video1 && echo VIDEO1-OK" | grep -q VIDEO1-OK || FAIL "/dev/video1 missing after insmod"

# 5. RC baseline confirmation (expect 4,004,945 B, 300/300 frames)
echo "--- confirm-1080 ---"
OUT=$(SB 240 "bash /tmp/confirm-1080.sh"); echo "$OUT"
echo "$OUT" | grep -q CONFIRM-PASS && echo "RC-BASELINE: PASS" || echo "RC-BASELINE: MISMATCH (see output above)"

# 6. derate CPU boost to 1200 MHz (fleet policy) AND persist it (survives future forced reboots;
#    stability policy; encode is HCODEC-bound so ~zero cost)
echo "--- persist-derate ---"
SB 20 "cp /tmp/derate-cpu.sh /usr/local/sbin/ && chmod 755 /usr/local/sbin/derate-cpu.sh && echo SBIN-OK" | grep -q SBIN-OK \
  || echo "WARN: could not install /usr/local/sbin/derate-cpu.sh"
OUT=$(SB 30 "bash /tmp/persist-derate.sh 1200000000"); echo "$OUT"
echo "$OUT" | grep -q PERSIST-PASS && echo "DERATE: PASS (1200 MHz, persisted via cpu-derate.service)" || echo "DERATE: FAILED (falling back to one-shot)"
echo "$OUT" | grep -q PERSIST-PASS || SB 30 "bash /tmp/derate-cpu.sh 1200000000"

# 7. post-run dmesg sanity
echo "--- dmesg tail ---"
SB 20 "dmesg | tail -15"
echo "RECOVER-DONE"
