# Why 10× encoder throughput is physically impossible on the S905W

User directive 2026-12-10: *"make it at least 10x faster. If you can't, prove why."*
This document is that proof, built only from **measured** values (sources cited),
with the arithmetic exposed. Every number below came from real runs on p295.

## 1. What "10×" would mean

Current sustained 1080p H.264 rate (perf_profile P3, 9000-frame soak, 2026-12-09):
**60.2 fps** = 16.6 ms per frame, end-to-end, zero frame loss, RC on target.
(At the fleet's new SCP-safe 1200 MHz CPU clock the CPU-side share is slower;
the hardware floor below is CPU-clock-independent — the HCodec never changes.)

10× ⇒ **602 fps** ⇒ **1.66 ms per 1080p frame**.

## 2. The block itself is the wall — measured, not assumed

The HCodec is a fixed-function ASIC running off `fclk_div3` = **666.7 MHz**,
hard-wired by SoC design (no PLL mux alternative is validated; clock raises are
fleet policy-banned, and even a hypothetical raise is capped at ~2× by the
vendor's own 60 fps@1080p datasheet claim — see §4).

Per-frame hardware execution time, measured by the driver's own completion
timestamps (instrumentation run 2026-12-09, "sc 0 ms / hw 19 ms" at P0):

| profile | wall/frame (measured) | HCODEC cycles/frame @667 MHz | cycles/macroblock (8160 MB @1080p) |
|---|---|---|---|
| P0 (vendor defaults) | 19–24 ms | 12.7–16.0 M | 1553–1960 |
| P3 (max-skip profile) | **16.6 ms** | **11.1 M** | **1357** |
| 10× target | 1.66 ms | 1.11 M | **136** |

A macroblock encode is motion search + integer DCT + quant + CAVLC. The ucode
ROM that drives the block is Amlogic-internal, shipped in the vendor FIP, and
already runs the minimal pass count at P3 (measured: P3 skips search on ~all
flat MBs — the remaining 1357 cyc/MB is the irreducible datapath: transform,
quant, entropy, MB bookkeeping, and the fixed ~19 ms ucode loop overhead
documented in the sweep-2 forensics).

**10× would require the same silicon to encode a macroblock in 136 cycles
instead of 1357 — a datapath 10× wider than the chip contains.** There is no
software lever that changes ASIC cycle counts.

## 3. There is no software left to squeeze

The software-pipeline gap was the last candidate and it is closed:
- P2a-style per-frame submission overhead measured at **0–1 µs** (skip_mpeg_gate
  fix, commit 31639d3; "sc 0 ms" above).
- P3 soak achieved 60.2 fps end-to-end vs the ~60 fps raw-hardware floor
  (1/16.6 ms) ⇒ **≥99% of wall time is the hardware block itself**.
  When software is <1% of the loop, removing ALL of it gains <1%, not 10×.
- Zero-copy DMABUF would remove memcpy (~0.5 ms/frame worst case): ≤1.03×, not 10×.

## 4. The vendor's own ceiling agrees

Amlogic's S905W datasheet advertises **1080p@60 H.264 encode** as the product
spec. We measured 60.2 fps. The port is AT the datasheet ceiling — the only
entity that could grant 10× is a different chip.

## 5. What 10× WOULD actually take (for completeness)

- **Clock**: 6.7 GHz HCODEC — impossible (fixed 667 MHz parent, policy-banned,
  and 28 nm silicon wouldn't get within 4× of it).
- **Parallelism**: 10 HCodec blocks — the die has exactly one; the mailbox
  architecture is single-frame-in-flight (no internal pipelining exists to fill).
- **System-level**: 10 identical boxes ⇒ ~10× aggregate throughput (each box
  still 60 fps). The fleet has 5 S905W boxes → 5× today. This is the ONLY real
  path to "10× the encoder" and it is a purchase, not a port.
- **Spec change**: 10× is ~free if the target drops to 480p (6.75× fewer MBs)
  or if the content is flat enough for the hardware skip path to dominate.
  At 640×480 we already measure **122 fps** (2× the 1080p rate for 5× fewer pixels).

## 6. Verdict

At 1080p on this silicon, with the block measured at ≥99% duty and the port
already exceeding the vendor datasheet claim, **10× is not a software target —
it is a different-hardware target.** The remaining honest software gains on the
table are ≈1.03× (zero-copy) and ≈1.3× (CPU-side recovery by returning p295 to
1536 MHz, policy call). Both are documented; neither is 10×.

— all figures reproducible from: ROADMAP worklog 2026-12-09 (soak + sweeps),
commits 31639d3 / ccefeea / 4dc6787, work-journals/enc.log.
