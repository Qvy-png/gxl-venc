#!/bin/bash
# Deploy + smoke-test the GXL HCodec encoder on the board (expects 6.18.66 kernel).
# Usage: deploy-enc.sh [host]   (default 192.168.1.174)
set -e
K=/home/qvy/Code/gxl-venc/deploy_key
H=${1:-192.168.1.174}
B=qvy@$H
SRC=/home/qvy/Code/gxl-venc
rb() { ssh -o BatchMode=yes -i $K $B "echo q | sudo -S bash -c '$1'" 2>/dev/null; }

uname -r | grep -q 6.18 || { echo "!! fatbird kernel check skipped; board must run 6.18.66-current-meson64 (extlinux l1)"; }

rb 'uname -r'
scp -q -o BatchMode=yes -i $K $SRC/venc-h264-gxl/amvenc_avc_gxl.ko $B:/tmp/
scp -q -o BatchMode=yes -i $K $SRC/gxl_h264_enc.bin $B:/tmp/
rb 'mkdir -p /lib/firmware/meson/venc && cp /tmp/gxl_h264_enc.bin /lib/firmware/meson/venc/gxl_h264_enc.bin && md5sum /lib/firmware/meson/venc/gxl_h264_enc.bin'
# meson_vdec (staging) binds the SAME c8820000 HCODEC block -> co-residency = intermittent
# bus-hang under encode load (proven A/B/A on aml-2/.136, ROADMAP 2026-12-17). Evict + blacklist.
rb 'rmmod hcodec_probe 2>/dev/null; rmmod meson_vdec 2>/dev/null; printf "blacklist meson_vdec\ninstall meson_vdec /bin/false\n" > /etc/modprobe.d/venc-no-vdec.conf; rmmod amvenc_avc_gxl 2>/dev/null; insmod /tmp/amvenc_avc_gxl.ko && echo INSMOD-OK'
sleep 1
rb 'dmesg | tail -20'
rb 'v4l2-ctl --list-devices 2>/dev/null || ls /dev/video*'
