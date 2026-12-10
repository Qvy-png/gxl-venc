# gxl-venc — HCodec H.264 encoder port for Amlogic GXLX2 (S905L2)

Hardware H.264 encoding on meson-gxlx2 (S905L2, 1 GB RAM) mainline Linux via the
Amlogic **HCodec** block (in-house AVC encoder, CAVLC, 1080p-class, IRQ SPI 45
"mailbox_2"). Not the Hantro H1 — that path is RK3399 only. No HEVC encode
exists on GXL (WAVE420L is SM1+ only).

Target kernel: **7.2.15-edge-meson64** (board extlinux `l0`, shared with the
HEVC decoder work). The module also builds against 6.18.66 (dual-kernel
version gates in `venc_v4l2.c`); it has only ever *run* on 7.2 — first insmod
on stock 6.18 hard-hung the board (suspect in-tree `meson_vdec` auto-binding
the same `gx-vdec` DT node / DOS clock domain).

## Status: DONE (2026-12-09) — P / RC / S / C / R all green

| Area | Result |
|---|---|
| **Throughput** | **34.8 fps sustained 1080p** (300f in 8.629 s, ffprobe-verified), 36.4 fps encoder-only (file input), **122 fps** at 640×480. Raw HW per-frame time 19–24 ms (~45 fps ceiling at the fixed fclk_div3 clock). |
| **Rate control** | Proportional + leaky-bucket integral (QP-driven loop in the wrapper — the HW has no RC canvas). Actual/target ratio **0.81–1.06** across a content×bitrate matrix. |
| **Quality** | Tail PSNR **47.9–65.4 dB** @ 4 M/testsrc (spot 59.3 dB); 47.4 dB at 640×480. RC ramps from a cold start over ~28 frames. |
| **Stability** | S-matrix ×2 (incl. final style ko): 5×(rmmod+insmod+300f 1080p) all 300/300 frames, bit-identical 6 957 619 B output every run, zero hangs/wedges; 5 extra reload cycles clean. 30-min continuous 1080p soak: see `ROADMAP.md` worklog. |
| **Code** | checkpatch-clean: 0 errors, 7 accepted warnings (4× intentional `LINUX_VERSION_CODE` dual-kernel gates + 3 paired constant comparisons). |

### Key root-cause findings (the hard-won parts)

1. **The 3.3–4.5 fps ceiling was a wrong clock gate.** Enabling
   `HHI_MPEG_CLK_CNTL` (the SM1 "dos clk" stand-in ported verbatim) stalls
   *every* access to the whole `0xc8820000` DOS window at ~650 µs on GXL —
   interconnect timeout path, wrong mux value. HCODEC never needed it:
   `skip_mpeg_gate` (default on, commit 31639d3) collapsed register access to
   0–1 µs and per-frame software cost to ~0 ms. Never reuse the SM1 compat
   offset 0xa4 on GX — it is not a clock register there and the write
   bus-hangs the SoC.
2. **GXL power-on order differs from SM1** (vendor order hard-hangs):
   AO `PWR_CNTL0(0x10) &= ~0x18` → `GEN_PWR_SLEEP0(0xe8) &= ~0x3` →
   `GEN_PWR_ISO0(0xec) &= ~0x30` → **then** `HHI_VDEC_CLK_CNTL` (byte 0x1e0
   in the mainline hhi window; HDEC_L6 = mux fclk_div3 | gate) →
   `DOS_SW_RESET1` pulse → `DOS_GCLK_EN0[26:12]=0x7fff` →
   `DOS_MEM_PD_HCODEC=0` → `GEN_CTRL0` toggle. Clocking while asleep/isolated
   = instant CBUS hang.
3. **Any console printk in the encode hot path hard-hangs this S905L2**
   (bisect-proven, even process-context `pr_info` between submissions).
   Instrumentation must use a ring buffer dumped at rmmod (`perf-instrument`
   branch).
4. **Completion IRQ must be requested at manager init**, not in the vendor
   misc-device instance path the V4L2 wrapper never reaches.

## Usage

```bash
# build (podman, against a full kernel tree mounted read-only — see skill)
make -C <kdir> ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- M=$PWD/venc-h264-gxl modules
# deploy: ko + gxl_h264_enc.bin -> /lib/firmware/meson/venc + insmod
./deploy-enc.sh 192.168.1.174
```

ffmpeg (V4L2 m2m at `/dev/video1`):

```bash
ffmpeg -f lavfi -i "testsrc=size=1920x1080:rate=30" \
  -c:v h264_v4l2m2m -b:v 4M -r 30 -pix_fmt nv12 out.h264
```

Pitfalls that bite:
* `-pix_fmt nv12` is **required** — lavfi's yuv420p auto-negotiates NM12
  (mplane), which the port rejects.
* Match `-framerate`/`rate` on the input to `-r` on the output — rawvideo
  defaults to 25 fps and ffmpeg silently duplicates frames into the encoder.
* PSNR must be computed planar-vs-planar (NV12 UV is interleaved; reading an
  NV12 file as I420 scrambles chroma → bogus ~12 dB).
* Do **not** run encoder and HEVC decoder tests concurrently on the same board
  — they share the DOS clock/reset domain.

## Performance profiles (`perf_profile`)

The ~19 ms/frame HW wait is ucode motion-estimation work, not a pixel-rate
limit — so the ceiling is tunable in software (clocks stay fixed at
HDEC_L6 = fclk_div3 by policy). Select a profile at insmod (`perf_profile=0..3`,
cumulative presets applied inside `InitEncodeWeight`) or tune the live knobs
per frame via `/sys/module/amvenc_avc_gxl/parameters/` (`me_*`, SAD/V3-skip
thresholds — root-owned 0664, write with sudo and **read back to verify**:
an unprivileged restore silently fails and leaves the board on the last profile).

| profile | knobs added | testsrc2 1080p@4M (hard) | testsrc 1080p@4M (simple) |
|---|---|---|---|
| P0 (default) | vendor defaults | 44 fps, 32.3 dB | 39.4 fps, 61.98 dB |
| P1 | SAD early-stop | 55 fps, 32.3 dB | 40.7 fps, 61.99 dB |
| P2 | + MV-merge / sub-partition cut | 54 fps, 32.7 dB | 40.8 fps, 62.40 dB |
| P3 | + aggressive V3 force-skip | **63 fps, 36.2 dB** | 40.6 fps, 57.83 dB |

9000-frame soak gate (testsrc2, mid-window PSNR frames 4000–4019, zero-loss
required):

| profile | fps | kbps (ratio) | frames | PSNR (window) |
|---|---|---|---|---|
| P0 | 41.9 | 4912 (1.228x) | 9000/9000 | 26.71 dB |
| P2 | 49.6 | 4985 (1.246x) | 9000/9000 | 26.71 dB |
| **P3** | **60.2** | **3997 (0.999x)** | 9000/9000 | **27.30 dB** |

Gate: P3 ships if its window PSNR is within 2 dB of the P0 baseline — P3 is
+0.59 dB over P0, 44 % faster, and the only profile whose RC lands on target.
P3 also dominates P2 (faster, equal quality, no overshoot). Post-gate
stability re-run on P3: 5×300f 1080p@4M all 300/300 frames, size stable
4.869–4.874 MB, zero hangs. Profiles are **content-dependent**: on clean
synthetic content every frame is already cheap (no speed delta) and P3's
force-skip *costs* ~4 dB; the gains only appear when ME actually struggles
(noisy/complex content). Recommendation: P3 for throughput-bound noisy
content, P0/P2 for quality-sensitive simple content.

### Single-stream zero-copy path (`tools/enc_stream.c`, 2026-12-10)

The measured 85.3 fps flat-content floor (see `docs/PROOF-10x-impossible.md`)
is reachable by a real client without ffmpeg: `enc_stream` allocates 5 DMA
buffers on the OUTPUT queue, exports them (`VIDIOC_EXPBUF`), fills the 2-buffer
source ring in place, and **imports** the other 3 into the CAPTURE queue
(`V4L2_MEMORY_DMABUF` QBUF) so the bitstream lands in buffers a downstream
consumer takes over the same dma-buf — zero copies across driver boundaries.
DQBUF is busy-polled (`O_NONBLOCK` spin), removing poll()/wakeup latency.
Measured 3000-frame sustained @1200 MHz, P0, GOP 60, 4M target declared at 30 fps:

| content | steady fps | mean ms/f | frames | PSNR |
|---|---|---|---|---|
| flat gray (screen-like) | **85.8** | 11.55 | 3000/3000 | 43.9 dB (chroma inf; RC pins QP at ceiling on zero-cost content) |
| screen (gray + solid windows) | **85.8** | 11.57 | — | — |
| testsrc2 (noisy, 90-frame cycle) | **44.9** | 18.7 | 3000/3000 | 32.1 dB avg |

Content dependence is the whole story: the block is flat-out at ~11.6 ms/frame
on anything compressible, and ME work dominates on noise. Note the RC budgets
per-frame at the *declared* rate — feeding 45 fps against a 30 fps declaration
lands the real bitrate at ~target x actual/declared (6-7 Mbps here); declare
the true rate with `S_PARM` when constant bitrate matters.

**Pathological content:** per-pixel random (LCG) noise deterministically fails
the first IDR (`hw_status` invalid -> `-EIO`) and wedges the block until
`rmmod`+`insmod`; real camera noise (testsrc2-class) is fine. The failure is
in the intra search on incompressible frames, not in the zero-copy path.

## Known limitations

* **CAVLC only.** The GXL ucode blob (`gxl_h264_enc.bin`) is CAVLC; the CABAC
  blob (`ga_h264_enc_cabac.bin`) is G12A+ hardware. `UCODE_MODE_FULL`
  requests are gated down to the GXL blob on this SoC.
* **No HEVC encode on GXL** (WAVE420L is SM1+).
* **Max resolution is 1080p-class (coded 1920x1088); oversize requests are
  rejected with `-EINVAL`** (fixed 2026-12-09). Historically the wrapper's
  `S_FMT` silently clamped to `MAX_W/MAX_H`, but ffmpeg's `h264_v4l2m2m`
  ignored the clamped format and kept feeding full-size frames; the encoder
  then read the oversized buffer with the clamped stride → folded/sheared
  output that still decoded 1:1 (PSNR 10.3 dB, visually scrambled — the "4K"
  probe). `venc_s_fmt_out` now rejects anything above 1920x1088 so clients
  fail loudly; `TRY_FMT` keeps clamping per V4L2 semantics.
* **QP-floor/ceiling content limits:** out-of-range bitrate targets pin at
  QP10/QP51 (testsrc tops out ~3.3 Mbps, testsrc2 floors ~5.5 Mbps) — no
  QP-based RC can beat the physics; the acceptance matrix pairs content to
  target.
* **HCODEC wedge recovery needs a full power discharge.** A failed exotic-format
  encode can wedge the block (every command returns hw-status -EIO at all
  resolutions); rmmod/insmod and even a warm reboot do NOT recover — the block
  sits in the always-on domain (unplug 30–60 s). Port gap for upstream:
  `avc_poweron`'s `DOS_SW_RESET1` pulse is insufficient after a wedged ucode.
* **6.18 runtime unvalidated** (builds clean; first insmod hard-hung — see
  status note). Pre-existing `-Wmissing-prototypes` vendor gaps on 6.18
  builds: upstream cleanup item.
* ~~45 fps raw-HW ceiling~~ **BROKEN by `perf_profile` (P2c):** the per-frame
  HW wait is ucode ME work, not pixel rate — P3 sustains **60.2 fps** 1080p
  (9000f soak, zero-loss) at the fixed HDEC_L6 (fclk_div3) clock. Clock raises
  remain off-limits by user policy (stability over speed); see Performance
  profiles above for the quality tradeoff.

## Layout

| Path | What |
|---|---|
| `venc-h264-gxl/` | the ported module: vendor `encoder.c` + V4L2 m2m wrapper (`venc_v4l2.c`) from [ray38080289/meson-sm1-codecs](https://github.com/ray38080289/meson-sm1-codecs) (MIT/GPL-2.0), `compat.c/h` rewritten for GX |
| `venc-h264-gxl/venc.c` | raw NV12 stdin → Annex-B stdout CLI over `/dev/amvenc_avc` (static aarch64 build: `venc-aarch64`) |
| `probe/` | Phase-0 register probe (`hcodec_probe.c`, params: `do_init stop_at clk_mode order_ao_first skip_hc skip_wtest`) + `ladder.sh` hang-bisect automation |
| `deploy-enc.sh`, `variants.sh`, `soak-30min.sh` | deploy, param-matrix runner, endurance soak |
| `gxl_h264_enc.bin` | HCodec ucode (24 576 B, md5 548df082…, from vendor image KCAP pack) → `/lib/firmware/meson/venc/` |
| `vendor_encoder_4.9.c`, `*.h` | ground-truth vendor sources (osmc/vero3-linux amlogic-4.9) |
| `live.dtb` | board mainline DTB snapshot |
| `ROADMAP.md` | task list, completion criteria, full dated worklog |

## Board facts

- aml-rouge-p295: wired `192.168.1.174` / wifi `.178` (warm reboots can stall
  the PHY — try the other interface), user `qvy` (pw `q`, sudo), deploy key
  `deploy_key` (gitignored). CMA 256 MB — ample for 1080p NV12 pools.
- systemd holds `/dev/watchdog0` (RuntimeWatchdog=1 min) — kernel hangs
  auto-recover; userspace stalls recover via UART SysRq s+b. A CBUS stall can
  still kill the petting path → power cycle as last resort.

Deep background, register traps and the build/debug loop: Hermes skill
`gxl-hcodec-enc-port` (+ `v4l2-vpu-benchmarking` for the decoder side).
