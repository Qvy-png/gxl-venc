# gxl-venc — H.264 hardware encoder on Amlogic GXL (S905L2), mainline

The Amlogic "HCodec" block on meson-gxlx2 (S905L2, 1 GB RAM TV boxes) is an
in-house AVC encoder: CAVLC, 1080p-class, IRQ SPI 45 ("mailbox_2"). Not the
Hantro H1 — that path is RK3399 only — and there is no HEVC encode on GXL
(WAVE420L is SM1+). Upstream has no driver for it. This repo carries a
working port: the vendor `amvenc_avc` encoder core wrapped as a V4L2
m2m device, built and tested against 7.2-edge-meson64 (it also builds
against 6.18 with version gates, but has only ever *run* on 7.2 — first
insmod on stock 6.18 hard-hung the board, suspected in-tree `meson_vdec`
auto-binding the same DT node / DOS clock domain).

## What it does

Sustained 1080p H.264 encode on a 1 GHz quad-A53 with no clock changes:

| path | rate | notes |
|---|---|---|
| ffmpeg `h264_v4l2m2m` | ~34 fps | the CLI's per-frame copies dominate (see below) |
| venc CLI, P3 profile | 60.2 fps | 9000-frame soak, zero loss |
| `tools/enc_stream` zero-copy, P3 + tuned knobs, constant QP24 | **80.1 fps sustained** (3000f soak) | PSNR 47.1 dB decode-back verified |

The block is single-in-flight and its clock is fixed at fclk_div3 (667 MHz)
— measured all-skip floor is 11.6 ms/frame (85.3 fps), so the zero-copy
path sits within 6% of the hardware's theoretical ceiling. `docs/` has the
floor measurement and the proof that the remaining gap is per-MB pipeline
cost, not anything a knob reaches: I exposed and swept essentially every
speed-relevant register field in the block (motion search, V3/V4 force-skip,
intra breadth, coefficient dropping) and the residual is irreducible at this
clock.

Rate control is a proportional + leaky-bucket loop in the wrapper (the HW has
no RC canvas); actual/target lands within 0.81–1.06 across a content×bitrate
matrix. Constant-QP mode is both simpler and faster — the bucket's per-frame
QP jitter costs real hardware time.

## The hard-won parts

1. **A wrong clock gate caused a 10× slowdown.** Enabling `HHI_MPEG_CLK_CNTL`
   (the SM1 "dos clk" stand-in, ported verbatim) stalls *every* access to the
   whole 0xc8820000 DOS window at ~650 µs on GXL — interconnect timeout path,
   wrong mux value. HCODEC never needed it. `skip_mpeg_gate` (default on)
   collapsed register access to 0–1 µs. Never reuse the SM1 compat offset 0xa4
   on GX — it isn't a clock register there and the write bus-hangs the SoC.
2. **GXL power-on order differs from SM1** (the vendor order hard-hangs):
   AO PWR_CNTL0 &= ~0x18 → GEN_PWR_SLEEP0 &= ~0x3 → GEN_PWR_ISO0 &= ~0x30 →
   *then* HHI_VDEC_CLK_CNTL (byte 0x1e0 in the mainline hhi window) →
   DOS_SW_RESET1 pulse → DOS_GCLK_EN0 → DOS_MEM_PD_HCODEC=0 → GEN_CTRL0
   toggle. Clocking while asleep or isolated is an instant CBUS hang.
3. **Any console printk in the encode hot path hard-hangs this SoC** —
   bisect-proven, even process-context `pr_info` between submissions.
   Instrumentation has to use a ring buffer dumped at rmmod.
4. **The completion IRQ must be requested at manager init**, not in the vendor
   misc-device instance path the V4L2 wrapper never reaches.
5. **perf_profile presets.** The per-frame hardware wait is ucode
   motion-estimation work, not pixel rate, so the ceiling is tunable in
   software: `perf_profile=0..3` (cumulative, applied at module init —
   writing it via sysfs after load does nothing) plus ~20 live knobs under
   `/sys/module/amvenc_avc_gxl/parameters/` re-read per frame. P3 (SAD
   early-stop + sub-partition cuts + aggressive V3 force-skip) roughly
   doubles throughput on noisy content and can *raise* PSNR there, because
   force-skip converts MBs ME was struggling with into skips. Profiles are
   content-dependent: on clean synthetic content all profiles are equal.
   The shipped knob set on my boards is P3 plus a handful of beyond-P3 skip
   thresholds (see ROADMAP, 2026-12-17 entries).

## Usage

Build (against a full kernel tree; podman + aarch64 gcc works fine):

```
make -C <kdir> ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- M=$PWD/venc-h264-gxl modules
```

Deploy: `./deploy-enc.sh <board-ip>` copies the ko and `gxl_h264_enc.bin`
to `/lib/firmware/meson/venc/` and loads it. ffmpeg:

```
ffmpeg -f lavfi -i "testsrc=size=1920x1080:rate=30" \
  -c:v h264_v4l2m2m -b:v 4M -r 30 -pix_fmt nv12 out.h264
```

Pitfalls that bit me:

- `-pix_fmt nv12` is **required** — lavfi's yuv420p auto-negotiates NM12
  (mplane), which the port rejects.
- Match input `-framerate` to output `-r` — rawvideo defaults to 25 fps and
  ffmpeg silently duplicates frames into the encoder.
- PSNR must be computed planar-vs-planar. NV12 UV is interleaved; reading an
  NV12 file as I420 scrambles chroma and gives a bogus ~12 dB.
- Don't run encoder and decoder tests concurrently on one board — they share
  the DOS clock/reset domain, and co-residency causes intermittent bus hangs.
- A failed exotic-format encode can wedge HCODEC hard: every command returns
  hw-status -EIO at all resolutions, and neither module reload nor warm
  reboot recovers — the block sits in the always-on domain, so it needs a
  full power discharge (unplug 30–60 s). Upstream gap: `avc_poweron`'s
  DOS_SW_RESET1 pulse is insufficient after a wedged ucode.

## Layout

| Path | What |
|---|---|
| `venc-h264-gxl/` | the ported module: vendor `encoder.c` + V4L2 m2m wrapper, from [ray38080289/meson-sm1-codecs](https://github.com/ray38080289/meson-sm1-codecs) (MIT/GPL-2.0) with `compat.c/h` rewritten for GX |
| `venc-h264-gxl/venc.c` | raw NV12 stdin → Annex-B stdout CLI over `/dev/amvenc_avc` |
| `tools/enc_stream.c` | the zero-copy benchmark client (DMABUF ring, busy-poll) — this is what reaches 80 fps |
| `tools/enc_floor.c` | all-skip floor measurement harness |
| `probe/` | Phase-0 register probe + hang-bisect ladder |
| `gxl_h264_enc.bin` | HCodec ucode (24 576 B, from the vendor image KCAP pack) |
| `docs/` | floor proof, ME parameter map, register forensics |
| `ROADMAP.md` | dated work log |

## Known limitations

- CAVLC only (the GXL ucode blob is CAVLC; CABAC is G12A+ hardware).
- Max resolution is 1080p-class (coded 1920x1088); oversize requests are
  rejected with `-EINVAL`. Historically `S_FMT` silently clamped and ffmpeg
  kept feeding full-size frames, producing folded/sheared output that still
  decoded 1:1 — frame-count checks cannot catch that class of bug; always
  decode back and measure PSNR before trusting a new size.
- Per-pixel random noise deterministically fails the first IDR (-EIO) and
  wedges the block until module reload. Intra search on incompressible
  frames is the trigger; real camera noise is fine.
- Clocks are fixed by design choice on my fleet (stability over speed), so
  every number here is at fclk_div3 / 1200 MHz CPU.
