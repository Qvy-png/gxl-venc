# gxl-venc — HCodec H.264 encoder port for Amlogic GXL (S905W wall panel)

Goal: hardware H.264 encoding on meson-gxlx2 (S905W, 1 GB) mainline Linux via
the Amlogic **HCodec** block (in-house AVC encoder, CAVLC, 1080p-class,
IRQ SPI 45 "mailbox_2"). Not the Hantro H1 — that path is RK3399 only.

Target kernel for this work: **6.18.66-current-meson64** (board extlinux `l1`),
per user directive — the 7.2-edge kernel stays reserved for the HEVC decoder
bring-up. Encoder is a pure out-of-tree module.

## Status (2026-12-06)

- ✅ **Phase 0 PASSED — the HCodec block exists on this S905W and answers.**
  Probe read live reset-state values from DOS+0x4000 and a field-masked RW
  register (write-test `5a5a00f0` → read `005a00f0`).
- ✅ **GXL power-on recipe cracked** (vendor/SM1 order hard-hangs the CBUS):
  1. `AO PWR_CNTL0(0x10) &= ~0x18`
  2. `AO GEN_PWR_SLEEP0(0xe8) &= ~0x3`   (HCODEC sleep [1:0])
  3. `AO GEN_PWR_ISO0(0xec) &= ~0x30`    (HCODEC iso [5:4]) — **before the clock!**
  4. `HHI_VDEC_CLK_CNTL(0x1e0)`: mux=fclk_div3 (bit25), gate (bit24)  [HDEC_L6]
  5. `DOS_SW_RESET1` pulse → `DOS_GCLK_EN0` bits[26:12]=0x7fff → `DOS_MEM_PD_HCODEC=0`
  6. `DOS_GEN_CTRL0` toggle
  Enabling the hcodec clock while the block is asleep/isolated = instant bus
  hang (watchdog may not recover — cost a power cycle).
- ✅ **Port builds clean** (`venc-h264-gxl/`, vermagic 6.18.66-current-meson64):
  vendor `encoder.c` + V4L2 m2m wrapper imported from
  [ray38080289/meson-sm1-codecs](https://github.com/ray38080289/meson-sm1-codecs)
  (MIT/GPL-2.0), with `compat.c/h` rewritten for GX and `avc_poweron` reordered
  to the recipe above. Only other delta: `v4l2_m2m_buf_copy_metadata(src,dst,true)`.
- ✅ Firmware `gxl_h264_enc.bin` (24576 B, md5 548df082…) extracted from the
  vendor image KCAP pack (`tvbox-extract/vendor.ext4:/lib/firmware/video/h264_enc.bin`).
- ✅ **FIRST HW ENCODE (2026-12-08)**: module insmods on 7.2.15-edge alongside meson_vdec,
  ffmpeg `h264_v4l2m2m` encoded 30×640×480 NV12 @2M → valid Annex-B, PSNR avg **47.7 dB**
  (near-lossless round-trip). Artifacts: /tmp/enc-smoke/.
- ▶ **Next steps**: low-overhead fps bench via /dev/amvenc_avc CLI path (ffmpeg path is CPU-bound at ~3.5-4.5 fps flat across resolutions — harness limit, not HCodec); rate-control fix (-b:v overshoot: 5.6× at 1M, 1.17× at 8M — wrapper CBR is QP-driven); stronger HCODEC reset in power-on (wedge recovery); GStreamer `v4l2h264enc`; upstream RFC.
- 📊 **Bench 2026-12-08 (ffmpeg lavfi path)**: 480p30 4.5fps · 720p60 4.1fps · 1080p30 3.5fps · 1080p60 3.3fps (600/600 frames, no hang). Bitrate accuracy 1.17× at 8M target. Artifacts /tmp/final-*.mp4.


## Layout

| Path | What |
|---|---|
| `venc-h264-gxl/` | the ported encoder module (`make KDIR=<6.18 tree>`; build recipe in skill) |
| `probe/` | Phase-0 register probe (`hcodec_probe.c`, params: `do_init stop_at clk_mode order_ao_first skip_hc skip_wtest`) |
| `ladder.sh`, `variants.sh`, `onestep.sh` | hang-bisect automation (re-pushes ko each round — /tmp is tmpfs!) |
| `deploy-enc.sh` | push ko + firmware + insmod + device check |
| `gxl_h264_enc.bin` | HCodec ucode (from vendor image; installs to `/lib/firmware/meson/venc/`) |
| `vendor_encoder_4.9.c`, `*.h` | ground-truth vendor sources (osmc/vero3-linux amlogic-4.9) |
| `live.dtb` | board mainline DTB snapshot |

## Board facts

- aml-p295-test: wired `192.168.1.174` / wifi `.178` (warm reboots migrate!),
  user `qvy` (pw `q`, sudo), deploy key `deploy_key` (gitignored).
- extlinux: `l0`=7.2.15-edge (decoder), `l1`=6.18.66-current (encoder).
- CMA 256 MB (191 free) — ample for 1080p NV12 pools.
- Watchdog 60 s via customize-image, but a CBUS stall during insmod can kill
  the petting thread → hard freeze → power cycle needed.

Deep background, register traps and the build loop: Hermes skill
`gxl-hcodec-enc-port` (+ `v4l2-vpu-benchmarking` for the decoder side).
