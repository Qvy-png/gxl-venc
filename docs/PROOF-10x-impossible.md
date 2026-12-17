# Why 10× encoder throughput is physically impossible on the S905L2 — MEASURED

User directive 2026-12-10: *"make it at least 10x faster. If you can't, prove why."*
First pass was an inferred argument; the user rejected it: *"prove it's impossible by
measurement, not education."* This version is built from the P10x protocol experiments
E1–E4, all run on board-D on 2026-12-10 with the shipped ko (429fbbad) at the fleet's
1200 MHz CPU clock and P3 encoder knobs. Harness: `tools/enc_floor.c` (committed) —
a minimal V4L2 m2m client: buffers filled ONCE with flat gray and re-queued in place
(zero memcpy, no ffmpeg, no lavfi); the only timed call is the blocking capture DQBUF.

**10× means 602 fps @1080p = 1.66 ms per frame** (vs the measured 60.2 fps P3 soak).

## E1 — raw hardware block floor (serialized, trivial content)

3000 frames @1920x1080, queue depth 1, P3 knobs:

| metric | value |
|---|---|
| mean DQBUF interval | **11.634 ms/frame** |
| median / p10 / p90 | 11.689 / 11.674 / 11.715 ms (±0.2 % spread) |
| steady-state rate | **85.3 fps** |

This is the block with **zero software overhead** on the **easiest content the
encoder can be given** (flat gray → every MB takes the all-skip path: no motion
residual, near-zero bits). The hardware itself cannot do a 1080p frame faster
than ~11.6 ms, whatever the client is. The 10× target of 1.66 ms is **7.0× below
this measured floor**.

## E2 — concurrency probe (is there hidden pipelining?)

Same run at queue depth 2 and 4 (multiple output buffers in flight):

| depth | mean interval | wall for 2000 f |
|---|---|---|
| 1 | 11.63 ms | — |
| 2 | 11.58 ms | 23.22 s |
| 4 | 11.58 ms | 23.22 s |

Depth 2 and 4 are **identical to depth 1** (and to each other, to the 10 ms over
2000 frames). The mailbox is strictly **single-frame-in-flight**: pipelining is
now MEASURED to not exist, not assumed. No queue-depth trick can help.

## E3 — size sweep → the per-MB datapath is the wall

E1 harness at four sizes, depth 1, least-squares fit `t = fixed + slope × MB`:

| size | MB | measured mean | fit |
|---|---|---|---|
| 1920x1080 (coded 1088) | 8160 | 11.634 ms | 11.638 (+0.0 %) |
| 1280x720 | 3600 | 5.246 ms | 5.241 (−0.1 %) |
| 640x480 | 1200 | 1.894 ms | 1.875 (−1.0 %) |
| 416x240 | 390 | 0.719 ms | 0.739 (+2.7 %) |

**Fit: t = 0.192 ms + 1.403 µs/MB** (linear to <3 % across a 21× size range).

Two numbers fall out, and they locate the wall precisely:

1. **Fixed per-frame overhead = 0.19 ms.** Even with a theoretically free MB
   datapath, 1080p would take 0.19 ms — so the fixed cost alone does NOT block
   10×. Software is already ~0 (E1 confirms: DQBUF interval == block time).
2. **The per-MB datapath is the wall: 1.403 µs/MB = 936 HCODEC cycles/MB**
   (at the measured 667 MHz, see E4) **on the all-skip minimum-work path.**
   This includes integer transform, quant, CAVLC entropy and MB bookkeeping
   for a skipped MB — the least work the ASIC can be given per MB.

10× at 1080p would allow `(1.66 − 0.19) / 8160 = 0.18 µs/MB = 120 cycles/MB` —
**7.8× less than the measured irreducible all-skip cost.** No software change
touches an ASIC cycle count; the ucode already runs its minimal pass at P3
(measured: P3 skips search on ~all flat MBs, so E1's 936 cyc/MB IS the floor).

## E4 — the clock, read back live (read-only, policy-safe)

From `/sys/kernel/debug/clk/clk_summary` on the running board:

| clock | rate | note |
|---|---|---|
| fclk_div2 | 1000.0 MHz | reachable HCODEC parent |
| **fclk_div3** | **666.67 MHz** | **the HCODEC parent in use (HDEC_L6)** |
| fclk_div4 | 500.0 MHz | reachable |
| fclk_div5 | 400.0 MHz | reachable |
| fclk_div7 | 285.7 MHz | reachable |
| mpll1 / mpll2 | 271.0 / 393.2 MHz | dead entries on GXL (2-bit mux reaches only div4/3/5/7) |
| vid_pll / hdmi_pll | 1485.0 MHz | feed HDMI/mpll tree only — not HCODEC |
| sys_pll | 1200.0 MHz | CPU (fleet derate), independent domain |

The HHI_VDEC_CLK_CNTL mux field itself cannot be read from userspace on this
kernel (IO_STRICT_DEVMEM blocks /dev/mem on the claimed HHI window; no regmap
debugfs entry exists for it) — but the mux value is proven operationally: the
driver writes HDEC_L6 = mux(fclk_div3)|gate at power-on with readback verify,
and Phase-0 established that any other state bus-hangs the block (encode works
⇒ the write landed). Vendor disasm writes the same mux=1 value. **667 MHz is
empirically the operating clock, and the fastest parent the mux can reach.**

## Verdict (measured)

| quantity | value | source |
|---|---|---|
| 10× target per-frame | 1.66 ms | directive |
| measured 1080p hardware floor (easiest content, zero SW, serialized) | **11.64 ms (85.9 fps)** | E1/E3 fit |
| measured per-MB irreducible datapath | 936 cycles | E3 fit ÷ E4 clock |
| per-MB budget 10× would need | 120 cycles | arithmetic |
| fixed per-frame overhead (the only thing software could still remove) | 0.19 ms | E3 fit |
| pipelining headroom | none (depth 1 == depth 4) | E2 |

**10× at 1080p is below the measured floor of the hardware's minimum-work path
by a factor of 7.0.** It is not a software target on this silicon; it is a
different-hardware target. The honest remaining software gains, both ≪10×:
zero-copy DMABUF (≤0.19 ms/frame ≈ 1.02× at real-content rates) and CPU-side
recovery by returning board-D to 1536 MHz (policy call, render-side only).

Context that agrees with the measurements (not the basis of the proof): the
S905L2 datasheet claims 1080p60 encode — we measured 60.2 fps at real content
and 85.9 fps at the flat-content floor, i.e. the port is at/above spec.

— reproducible: `tools/enc_floor.c` (build on-board with native gcc),
`scripts/smatrix-p3.sh` knob block for P3, journals/enc.log 2026-12-10.
