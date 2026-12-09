#!/bin/bash
# Board-side P2c(3) soak gate: soak-p2p3.sh <2|3|0>
# 9000f testsrc2 1080p@4M g30 at profile P (live knobs), zero-loss check + mid-stream PSNR.
set -u
PROF=$1
P=/sys/module/amvenc_avc_gxl/parameters

set_knobs() {
  # P1 layer (shared by 2 and 3)
  echo 0x8000    > $P/me_sad_enough_01
  echo 0x40022   > $P/me_sad_enough_23
  echo 0xFF4AB100 > $P/me_mv_merge_ctl
  if [ "$PROF" -ge 2 ]; then
    echo 0x02403000 > $P/adv_mv_ctl0
    echo 0x008000E0 > $P/adv_mv_ctl1
  fi
  if [ "$PROF" -ge 3 ]; then
    echo 0x40 > $P/v3_skip_sad_0; echo 0x180 > $P/v3_skip_sad_1
    echo 0x400 > $P/v3_skip_sad_2; echo 0x18 > $P/v3_l1_skip_max_sad
  else
    echo 0x10 > $P/v3_skip_sad_0; echo 0x60 > $P/v3_skip_sad_1
    echo 0x250 > $P/v3_skip_sad_2; echo 0x6 > $P/v3_l1_skip_max_sad
  fi
}

if [ "$PROF" = 0 ]; then
  # full vendor defaults
  echo 0x4000    > $P/me_sad_enough_01
  echo 0x20011   > $P/me_sad_enough_23
  echo 0xFF4AB080 > $P/me_mv_merge_ctl
  echo 0xC2403000 > $P/adv_mv_ctl0
  echo 0x008080E0 > $P/adv_mv_ctl1
  echo 0x10 > $P/v3_skip_sad_0; echo 0x60 > $P/v3_skip_sad_1
  echo 0x250 > $P/v3_skip_sad_2; echo 0x6 > $P/v3_l1_skip_max_sad
  echo "KNOBS-P0-RESTORED"
  for p in me_sad_enough_01 me_sad_enough_23 me_mv_merge_ctl adv_mv_ctl0 adv_mv_ctl1 v3_skip_sad_0 v3_skip_sad_1 v3_skip_sad_2 v3_l1_skip_max_sad; do printf "%s=%s " $p "$(cat $P/$p)"; done; echo
  exit 0
fi

set_knobs
echo "KNOBS-P$PROF $(cat $P/adv_mv_ctl0) $(cat $P/v3_skip_sad_0) $(cat $P/me_sad_enough_01)"
OUT=/tmp/soak_P$PROF.h264
t0=$(date +%s%N)
ffmpeg -nostdin -hide_banner -loglevel error -y \
  -f lavfi -i "testsrc2=s=1920x1080:r=30" -frames:v 9000 -pix_fmt nv12 -r 30 \
  -c:v h264_v4l2m2m -b:v 4M -g 30 "$OUT"
rc=$?
t1=$(date +%s%N)
SZ=$(stat -c%s "$OUT" 2>/dev/null || echo 0)
echo "ENCODE rc=$rc wall_ms=$(( (t1-t0)/1000000 )) size=$SZ kbps=$(( SZ*8/300/1000 )) fps=$(echo | awk -v t=$((t1-t0)) '{printf "%.1f", 9000/(t/1e9)}')"
echo "TEMP $(sensors 2>/dev/null | awk '/SoC/{print $2}') mem_free=$(awk '/MemFree/{print int($2/1024)}' /proc/meminfo)MB"
# zero-loss frame count
NF=$(ffprobe -v error -select_streams v:0 -count_frames -show_entries stream=nb_read_frames -of csv=p=0 "$OUT")
echo "FRAMES $NF/9000"
# mid-stream PSNR: frames 4000-4019 vs board-rendered reference
ffmpeg -nostdin -hide_banner -loglevel error -y -f lavfi -i "testsrc2=s=1920x1080:r=30" \
  -vf "trim=start_frame=4000:end_frame=4020,setpts=PTS-STARTPTS" -frames:v 20 -pix_fmt nv12 -f rawvideo /tmp/sref.nv12
ffmpeg -nostdin -hide_banner -loglevel error -y -i "$OUT" \
  -vf "select='between(n,4000,4019)',setpts=PTS-STARTPTS" -fps_mode passthrough -frames:v 20 -pix_fmt nv12 -f rawvideo /tmp/sdec.nv12
ffmpeg -nostdin -hide_banner -loglevel error -y -f rawvideo -pix_fmt nv12 -s 1920x1080 -i /tmp/sref.nv12 -pix_fmt yuv420p -f rawvideo /tmp/srefp.yuv
ffmpeg -nostdin -hide_banner -loglevel error -y -f rawvideo -pix_fmt nv12 -s 1920x1080 -i /tmp/sdec.nv12 -pix_fmt yuv420p -f rawvideo /tmp/sdecp.yuv
echo "PSNR $(ffmpeg -hide_banner -nostats -s 1920x1080 -pix_fmt yuv420p -i /tmp/sdecp.yuv -s 1920x1080 -pix_fmt yuv420p -i /tmp/srefp.yuv -lavfi psnr -f null - 2>&1 | grep -o 'average:[0-9.]*' | cut -d: -f2)"
rm -f /tmp/sref.nv12 /tmp/sdec.nv12 /tmp/srefp.yuv /tmp/sdecp.yuv "$OUT"
echo "SOAK-P$PROF-DONE"
