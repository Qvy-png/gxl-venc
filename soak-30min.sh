#!/bin/bash
# GXL HCodec 30-min continuous 1080p soak: 8 back-to-back 240s segments,
# module stays loaded the whole time (no rmmod between segments).
# Disk-bounded: each segment file is deleted after accounting; segment 4 is
# kept for post-soak ffprobe + PSNR sampling. Log: ~/soak.log (SD, survives reboot).
exec 9>/tmp/soak.lock
flock -n 9 || { echo "soak already running"; exit 1; }
LOG=$HOME/soak.log
echo "$(date +%H:%M:%S) SOAK-START ko=$(md5sum /tmp/amvenc_avc_gxl.ko | cut -c1-8) uptime=$(cat /proc/uptime | cut -d. -f1)" >> $LOG
for N in 1 2 3 4 5 6 7 8; do
  T0=$(date +%s)
  timeout 600 ffmpeg -nostdin -hide_banner -loglevel warning -stats -y \
    -f lavfi -i "testsrc=size=1920x1080:rate=30:duration=240" \
    -c:v h264_v4l2m2m -b:v 4M -r 30 -pix_fmt nv12 /tmp/soak-seg$N.h264 \
    >/tmp/soak-ff$N.log 2>&1
  RC=$?
  T1=$(date +%s)
  W=$((T1-T0)); [ $W -eq 0 ] && W=1
  SZ=$(stat -c%s /tmp/soak-seg$N.h264 2>/dev/null || echo 0)
  FR=$(grep -o 'frame= *[0-9]*' /tmp/soak-ff$N.log | tail -1 | grep -o '[0-9]*')
  FPS=$(echo "scale=1;$FR/$W" | bc)
  KBFPS=$(echo "scale=0;$SZ*8/$W/1000" | bc)
  echo "$(date +%H:%M:%S) seg$N rc=$RC frames=$FR bytes=$SZ wall=${W}s enc_fps=$FPS kbps=$KBFPS" >> $LOG
  [ $N -ne 4 ] && rm -f /tmp/soak-seg$N.h264
  if [ $RC -ne 0 ]; then echo "$(date +%H:%M:%S) SOAK-ABORT seg$N rc=$RC" >> $LOG; break; fi
done
echo "$(date +%H:%M:%S) SOAK-DONE uptime=$(cat /proc/uptime | cut -d. -f1)" >> $LOG
