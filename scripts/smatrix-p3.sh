#!/bin/bash
# s-matrix on P3 winner: 5x 300f 1080p@4M testsrc2, live knobs (no reloads), ffprobe each
set -u
P=/sys/module/amvenc_avc_gxl/parameters
echo 0x8000     > $P/me_sad_enough_01
echo 0x40022    > $P/me_sad_enough_23
echo 0xFF4AB100 > $P/me_mv_merge_ctl
echo 0x02403000 > $P/adv_mv_ctl0
echo 0x008000E0 > $P/adv_mv_ctl1
echo 0x40  > $P/v3_skip_sad_0; echo 0x180 > $P/v3_skip_sad_1
echo 0x400 > $P/v3_skip_sad_2; echo 0x18  > $P/v3_l1_skip_max_sad
echo "KNOBS-P3 $(cat $P/adv_mv_ctl0) $(cat $P/v3_skip_sad_1) $(cat $P/me_sad_enough_23)"
for i in 1 2 3 4 5; do
  OUT=/tmp/sm3_$i.h264
  t0=$(date +%s%N)
  ffmpeg -nostdin -hide_banner -loglevel error -y \
    -f lavfi -i "testsrc2=s=1920x1080:r=30" -frames:v 300 -pix_fmt nv12 -r 30 \
    -c:v h264_v4l2m2m -b:v 4M -g 30 "$OUT"
  rc=$?
  t1=$(date +%s%N)
  SZ=$(stat -c%s "$OUT" 2>/dev/null || echo 0)
  NF=$(ffprobe -v error -select_streams v:0 -count_frames -show_entries stream=nb_read_frames -of csv=p=0 "$OUT")
  echo "RUN$i rc=$rc wall_ms=$(( (t1-t0)/1000000 )) frames=$NF/300 size=$SZ"
  rm -f "$OUT"
done
echo "SMATRIX-P3-DONE"
