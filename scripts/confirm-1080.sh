#!/bin/bash
# confirm-1080.sh — on-board closure of the RC baseline question (ROADMAP 01:45 next-step).
# Re-runs the EXACT 00:20 baseline smoke: testsrc at REQUESTED size 1920x1080
# (NOT 1088 — pattern scales to requested size; 1088 content is ~35% easier and
# pins RC at qp_min = the false "drift" alarm). Expect 4,004,945 B +/- few bytes.
# Run ON THE BOARD as root: sudo bash /tmp/confirm-1080.sh
set -u
OUT=/tmp/cfm1080.h264
t0=$(date +%s%N)
ffmpeg -nostdin -hide_banner -loglevel error -y \
  -f lavfi -i "testsrc=size=1920x1080:rate=30:duration=10" \
  -pix_fmt nv12 -r 30 -c:v h264_v4l2m2m -b:v 4M "$OUT"
rc=$?
t1=$(date +%s%N)
SZ=$(stat -c%s "$OUT" 2>/dev/null || echo 0)
NF=$(ffprobe -v error -select_streams v:0 -count_frames -show_entries stream=nb_read_frames -of csv=p=0 "$OUT")
echo "CONFIRM rc=$rc wall_ms=$(( (t1-t0)/1000000 )) size=$SZ frames=$NF/300 expect=4004945"
if [ "$SZ" -gt 3990000 ] && [ "$SZ" -lt 4020000 ] && [ "$NF" = "300" ]; then
  echo "CONFIRM-PASS (baseline reproduced)"
else
  echo "CONFIRM-MISMATCH — investigate RC/content delta"
fi
rm -f "$OUT"
