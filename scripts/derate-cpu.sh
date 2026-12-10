#!/bin/bash
# derate-cpu.sh — lower the GXLX2 CPU boost target to test/ship the
# marginal-silicon hypothesis (p295 spontaneous hard hangs 2026-12-09/10:
# silent, no panic/pstore, sysrq dead, watchdog unfired — same signature as
# rouge-c's proven marginal 1632MHz hang). Encoder throughput is HCODEC-bound,
# so 1536 MHz costs the encode path ~nothing; user policy = stability first.
# Usage (root, on board): bash derate-cpu.sh [target_hz]   (default 1200000000)
# FLEET CLOCK POLICY (user order 2026-12-10): ALL S905L2 boards run SCP-safe
# 1200 MHz — this supersedes the tier-1 1536 default; 1200 is now tier-1.
# DRIVER-VERIFIED (2026-12-10, patch 0003 source): boost_store updates bp->target
# on success, so the driver's one-shot delayed re-boost (probe+15 s) keeps our
# value in BOTH orderings (before: no-op; after: our store wins). 1536 MHz =
# exactly 64x24 MHz XTAL -> passes the driver's whole-multiple check. Range gate
# is 600 M–2.2 G. No thermal/hotplug notifier re-applies the DT target.
# TIERED STRATEGY (2026-12-10): tier-1 = 1536 MHz (default, near-zero encode
# cost). If silent hangs RECUR at 1536, tier-2 = 1200000000 (50x24 MHz XTAL,
# exact multiple -> passes driver check; equals rouge-c's proven SCP-safe
# operating point where boost is disabled). Only after tier-2 also hangs
# does the WiFi 8189es race return as prime suspect. Encode is HCODEC-bound:
# even tier-2 costs ~nothing on throughput (hw wait 19 ms/frame dominates).
set -u
T=${1:-1200000000}
D=/sys/devices/platform/cpu-boost
[ -d "$D" ] || { echo "NO-BOOST-DEV: $D missing"; exit 1; }
echo "before: target=$(cat $D/target)"
echo "$T" > $D/boost || { echo "WRITE-FAILED"; exit 1; }
sleep 1
NOW=$(cat $D/target)
echo "after: target=$NOW"
[ "$NOW" = "$T" ] && echo "DERATE-PASS" || { echo "DERATE-MISMATCH"; exit 1; }
