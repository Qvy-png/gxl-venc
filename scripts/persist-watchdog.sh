#!/bin/bash
# persist-watchdog.sh — BOARD-side (run via sudo). Arm + persist the hardware
# watchdog so marginal-silicon hard hangs self-recover instead of waiting for a
# physical power cycle.
#
# WHY (offline proof, 2026-12-10 entry): meson_gxbb_wdt is clocked from <&xtal>
# (meson-gx.dtsi watchdog@98d0) = 24 MHz raw crystal, fully independent of the
# CPU/PLL tree — a CPU-domain stall CANNOT stop the counter. The watchdog never
# fired across the 22:33/22:52/01:08 hangs => it was NOT armed (systemd
# RuntimeWatchdog was off at hang time; the "contradictory ownership" checks
# now resolve to: PID1 holds the device but arming is config-driven).
#
# Idempotent: if RuntimeWatchdogUSec is already nonzero, just reports OK.
# Otherwise installs a system.conf drop-in and daemon-reexec's (arms live,
# no reboot needed; PID1 re-exec keeps all services).
set -u
CUR=$(systemctl show -p RuntimeWatchdogUSec --value)
echo "RuntimeWatchdogUSec before: $CUR"
if [ "$CUR" != "0" ] && [ "$CUR" != "infinity" ] && [ -n "$CUR" ]; then
    echo "WATCHDOG-OK (already armed: $CUR)"
    exit 0
fi
mkdir -p /etc/systemd/system.conf.d
cat > /etc/systemd/system.conf.d/60-runtime-watchdog.conf <<'EOF'
[Manager]
RuntimeWatchdogSec=60s
EOF
systemctl daemon-reexec
sleep 2
NEW=$(systemctl show -p RuntimeWatchdogUSec --value)
echo "RuntimeWatchdogUSec after: $NEW"
if [ "$NEW" != "0" ] && [ "$NEW" != "infinity" ] && [ -n "$NEW" ]; then
    echo "WATCHDOG-PERSIST-PASS"
else
    echo "WATCHDOG-PERSIST-FAIL (device may be held elsewhere; check fuser -v /dev/watchdog0)"
    exit 1
fi
