#!/bin/bash
# soak-1200-rebase.sh — re-baseline P0 and P3 9000f soak at fleet clock 1200 MHz
# (closes pending P0 same-window PSNR cell + re-baselines the 1632-MHz P2c numbers)
set -u
P=/sys/module/amvenc_avc_gxl/parameters

set_p0() {
  echo 0x4000     > $P/me_sad_enough_01
  echo 0x20011    > $P/me_sad_enough_23
  echo 0xFF4AB080 > $P/me_mv_merge_ctl
  echo 0xC2403000 > $P/adv_mv_ctl0
  echo 0x008080E0 > $P/adv_mv_ctl1
  echo 0x10  > $P/v3_skip_sad_0; echo 0x60  > $P/v3_skip_sad_1
  echo 0x250 > $P/v3_skip_sad_2; echo 0x6   > $P/v3_l1_skip_max_sad
}
set_p3() {
  echo 0x8000    > $P/me_sad_enough_01
  echo 0x40022   > $P/me_sad_enough_23
  echo 0xFF4AB100 > $P/me_mv_merge_ctl
  echo 0x02403000 > $P/adv_mv_ctl0
  echo 0x008000E0 > $P/adv_mv_ctl1
  echo 0x40  > $P/v3_skip_sad_0; echo 0x180 > $P/v3_skip_sad_1
  echo 0x400 > $P/v3_skip_sad_2; echo 0x18  > $P/v3_l1_skip_max_sad
}
verify() { # $1 = expected adv_mv_ctl0 (hex); sysfs reads back decimal
  local got=$(printf 0x%08X $(cat $P/adv_mv_ctl0))
  local want=$(printf 0x%08X $1)
  [ "$got" = "$want" ] || { echo "KNOB-VERIFY-FAIL adv_mv_ctl0=$got want=$want"; exit 1; }
  echo "KNOBS-OK adv_mv_ctl0=$got sad0=$(printf 0x%X $(cat $P/v3_skip_sad_0)) sad01=$(printf 0x%X $(cat $P/me_sad_enough_01))"
}

run_one() { # $1 = tag
  local T=$1
  local OUT=/tmp/soak_$T.h264 t0 t1 SZ NF
  t0=$(date +%s%N)
  ffmpeg -nostdin -hide_banner -loglevel error -y \
    -f lavfi -i "testsrc2=s=1920x1080:r=30" -frames:v 9000 -pix_fmt nv12 -r 30 \
    -c:v h264_v4l2m2m -b:v 4M -g 30 "$OUT"
  local rc=$?
  t1=$(date +%s%N)
  SZ=$(stat -c%s "$OUT" 2>/dev/null || echo 0)
  echo "[$T] ENCODE rc=$rc wall_ms=$(( (t1-t0)/1000000 )) size=$SZ kbps=$(( SZ*8/300/1000 )) fps=$(awk -v t=$((t1-t0)) 'BEGIN{printf "%.1f", 9000/(t/1e9)}')"
  NF=$(ffprobe -v error -select_streams v:0 -count_frames -show_entries stream=nb_read_frames -of csv=p=0 "$OUT")
  echo "[$T] FRAMES $NF/9000"
  ffmpeg -nostdin -hide_banner -loglevel error -y -f lavfi -i "testsrc2=s=1920x1080:r=30" \
    -vf "trim=start_frame=4000:end_frame=4020,setpts=PTS-STARTPTS" -frames:v 20 -pix_fmt nv12 -f rawvideo /tmp/sref.nv12
  ffmpeg -nostdin -hide_banner -loglevel error -y -i "$OUT" \
    -vf "select='between(n,4000,4019)',setpts=PTS-STARTPTS" -fps_mode passthrough -frames:v 20 -pix_fmt nv12 -f rawvideo /tmp/sdec.nv12
  ffmpeg -nostdin -hide_banner -loglevel error -y -f rawvideo -pix_fmt nv12 -s 1920x1080 -i /tmp/sref.nv12 -pix_fmt yuv420p -f rawvideo /tmp/srefp.yuv
  ffmpeg -nostdin -hide_banner -loglevel error -y -f rawvideo -pix_fmt nv12 -s 1920x1080 -i /tmp/sdec.nv12 -pix_fmt yuv420p -f rawvideo /tmp/sdecp.yuv
  echo "[$T] PSNR $(ffmpeg -hide_banner -nostats -s 1920x1080 -pix_fmt yuv420p -i /tmp/sdecp.yuv -s 1920x1080 -pix_fmt yuv420p -i /tmp/srefp.yuv -lavfi psnr -f null - 2>&1 | grep -o 'average:[0-9.]*' | cut -d: -f2)"
  rm -f /tmp/sref.nv12 /tmp/sdec.nv12 /tmp/srefp.yuv /tmp/sdecp.yuv "$OUT"
}

echo "=== SOAK-1200-REBASE start $(date) ==="
echo "freq=$(awk '/cpu MHz/{print $4; exit}' /proc/cpuinfo) cores=$(nproc) free=$(awk '/MemFree/{print int($2/1024)}' /proc/meminfo)MB"
set_p0; verify 0xC2403000
run_one P0
set_p3; verify 0x02403000
run_one P3
set_p0; verify 0xC2403000
echo "=== SOAK-1200-REBASE done $(date) — knobs restored P0 ==="
