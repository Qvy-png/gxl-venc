#!/bin/bash
# persist-derate.sh — on-board (root): make the CPU boost derate survive reboots.
# Rationale: every hard hang forces a power cycle, and the board comes back at
# the 1632 MHz boost default — exposed to the marginal-silicon hang signature
# until the loop re-applies derate-cpu.sh. This installs a systemd oneshot so
# the derate lands at boot with zero loop involvement. Idempotent.
# Usage (root, on board): bash persist-derate.sh [target_hz]  (default 1200000000)
# FLEET CLOCK POLICY (user order 2026-12-10): ALL S905L2 boards at SCP-safe
# 1200 MHz — supersedes the earlier tier-1 1536 default.
set -u
T=${1:-1200000000}
[ -f /usr/local/sbin/derate-cpu.sh ] || { echo "PERSIST-FAIL: derate-cpu.sh not in /usr/local/sbin"; exit 1; }
cat > /etc/systemd/system/cpu-derate.service <<EOF
[Unit]
Description=Derate S905L2 CPU boost to ${T} Hz (marginal-silicon stability policy)
After=local-fs.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/local/sbin/derate-cpu.sh ${T}

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable cpu-derate.service >/dev/null 2>&1
systemctl start cpu-derate.service
# verify: unit enabled + live target readback
EN=$(systemctl is-enabled cpu-derate.service 2>&1)
NOW=$(cat /sys/devices/platform/cpu-boost/target 2>/dev/null)
echo "unit-enabled=$EN live-target=$NOW"
[ "$EN" = "enabled" ] && [ "$NOW" = "$T" ] && echo "PERSIST-PASS" || { echo "PERSIST-MISMATCH"; exit 1; }
