#!/bin/bash
# derate-cpu.sh — lower the GXLX2 CPU boost target to test/ship the
# marginal-silicon hypothesis (p295 spontaneous hard hangs 2026-12-09/10:
# silent, no panic/pstore, sysrq dead, watchdog unfired — same signature as
# rouge-c's proven marginal 1632MHz hang). Encoder throughput is HCODEC-bound,
# so 1536 MHz costs the encode path ~nothing; user policy = stability first.
# Usage (root, on board): bash derate-cpu.sh [target_hz]   (default 1536000000)
set -u
T=${1:-1536000000}
D=/sys/devices/platform/cpu-boost
[ -d "$D" ] || { echo "NO-BOOST-DEV: $D missing"; exit 1; }
echo "before: target=$(cat $D/target)"
echo "$T" > $D/boost || { echo "WRITE-FAILED"; exit 1; }
sleep 1
NOW=$(cat $D/target)
echo "after: target=$NOW"
[ "$NOW" = "$T" ] && echo "DERATE-PASS" || { echo "DERATE-MISMATCH"; exit 1; }
