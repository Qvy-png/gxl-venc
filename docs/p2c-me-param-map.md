# P2c(1): Vendor GXL ucode ME-parameter map (disasm-verified)

Method: parsed every `codec_reg_write(bank, idx, val)` call out of
`~/Code/tvbox-extract/encoder.dis` (vendor GXL `encoder.ko`, ARM32) with a
register-arithmetic simulator over `avc_prot_init.constprop.5`,
`amvenc_avc_start_cmd`, `avc_init_ie_me_parameter.constprop.8`,
`convert_request` (inlined into `amvenc_avc_ioctl`), then cross-checked against
the vendor source (`~/Code/gxl-venc-sm1-ref/venc-h264/encoder.c`) and our port
(`venc-h264-gxl/encoder.c` — `avc_prot_init` is **byte-identical** to vendor,
diff = 0 lines).

## Architecture facts (what "search range / ref list / sub-pel" actually mean here)

- **ME search lives inside the ucode** (`gxl_h264_enc.bin`, RISC). The driver has
  NO explicit search-range register. Search *effort* is modulated by SAD
  early-stop thresholds, MV-merge controls, step weights, and the V3 hardware
  skip-decision block — all plain HCODEC registers (word indices, DOS+0x4000).
- **Reference list: single reference.** `IE_REF_SEL = 0`, one ref canvas pair
  (`ref_buf_canvas` = 3 canvases). No multi-ref knob exists in the driver.
- **Sub-pel:** `IE_ME_MODE` pixel-mode bits [6:5] are written **0** by the
  driver (vendor comment: "currently disable half and sub pixel"); quarter-pel
  refinement is performed internally by the ucode regardless.
- **GXL gating:** enum order GXBB 0x1f < GXTVBB 0x20 < **GXL 0x21** < TXL 0x23.
  So on S905L2: the `>= GXTVBB` blocks (V3 MV_SAD_TABLE, IPRED weights, CBR
  table, SAD_CONTROL_1 shift-strip, and the InitEncodeWeight zeroing of
  me_f_skip_*/me_mv_weight_*) are **ACTIVE**; the `>= TXL` V5 block is **not**.

## Per-frame command path (identical in vendor and our port)

```
cmd_info[] (a[56]) → convert_request → encode_wq_add_request → monitor thread
  → amvenc_avc_start_cmd → [need_reset: avc_prot_init] + avc_init_ie_me_parameter
  → WRITE_HREG(word idx) → ENCODER_STATUS=cmd kick → ucode runs ME+encode → IRQ
```

## Field map (word idx = HCODEC index; all values verified in the GXL binary)

### Mode-decision cost knobs (from `request`, hardcoded by convert_request)
| Reg | Idx | Vendor GXL value | Meaning |
|---|---|---|---|
| HCODEC_IE_WEIGHT | 0x1f35 | 0x05600655 (i16=0x560, i4=0x655) | intra-4/intra-16 SAD bias vs inter |
| HCODEC_ME_WEIGHT | 0x1f60 | 0x520 | inter ME SAD bias (MV cost offset) |
| HCODEC_SAD_CONTROL_0 | 0x1f3a | 0x05600655 | mirror of IE_WEIGHT fields |
| HCODEC_SAD_CONTROL_1 | 0x1f3b | 0x01110520 → **0x520** after the GXTVBB+ CBR block strips the shift bits (&0xffff) | sad_shift I16/I4/INTER = 1,1,1 + me offset |
| HCODEC_V3_F_ZERO_CTL_0 | 0x1f74 | 0x05700675 (i16+0x10, i4+0x20) | V3 zero-SAD fast-break thresholds |
| HCODEC_V3_F_ZERO_CTL_1 | 0x1f75 | 0x00030530 (me+0x10, type_hor_break=3) | " |

`convert_request` (vendor AND ours) does: `memset(request); me_weight=0x520;
i4_weight=0x655; i16_weight=0x560;` — disasm at 0x44e0–0x44f4 proves it.
Vendor *userspace* could override via `ADJUSTED_QP_FLAG` (cmd_info[17+] carries
quant tables + 3 weight **deltas** subtracted from the defaults). Our wrapper
never sets ADJUSTED_QP_FLAG → weights are always the defaults.

### Sub-partition / MV search knobs (compile-time #defines, both trees)
| Reg | Idx | Vendor GXL value | Fields |
|---|---|---|---|
| HCODEC_ADV_MV_CTL0 | 0x1f69 | 0xC2403000 | large_16x8=1, large_8x16=1, 8x8_weight=0x240, 4x4x4_weight=0x3000 |
| HCODEC_ADV_MV_CTL1 | 0x1f6a | 0x008080E0 | 16x16_weight=0x080, large_16x16=1, 16_8_weight=0x0E0 |
| HCODEC_ME_SKIP_LINE | 0x1f4d | 0x08202000 | step3/2 skip 8 lines, step1 skips 2 (ME line decimation) |

### ME early-stop / merge knobs (globals set by InitEncodeWeight at module init; exposed as `module_param … 0664` in BOTH vendor and our port)
| Reg | Idx | Effective GXL value | Source |
|---|---|---|---|
| HCODEC_ME_MV_MERGE_CTL | 0x1f55 | 0xFF4AB080 | all 8 merge enables on; mv_diff_16=0x12, mv_diff_8=0x2B, min_sad=0x80 |
| HCODEC_ME_STEP0_CLOSE_MV | 0x1f52 | 0x00040042 | big_sad=0x100, close_x/y=2 |
| HCODEC_ME_SAD_ENOUGH_01 | 0x1f50 | 0x00004000 | enough_1=4 (early-stop SAD) |
| HCODEC_ME_SAD_ENOUGH_23 | 0x1f51 | 0x00020011 | adv_mv_8x8_enough=0x20, enough_2=0x11 |
| HCODEC_ME_F_SKIP_SAD | 0x1f53 | **0** (GXTVBB+ zeroing) | |
| HCODEC_ME_F_SKIP_WEIGHT | 0x1f54 | **0** | |
| HCODEC_ME_MV_WEIGHT_01 | 0x1f56 | **0** | |
| HCODEC_ME_MV_WEIGHT_23 | 0x1f57 | **0** | |
| HCODEC_ME_SAD_RANGE_INC | 0x1f58 | 0x00000001 | only step0 has SAD range increment 1 |

Pitfall: `InitEncodeWeight()` runs inside `encode_wq_init()` (module init,
after param parse) and **overwrites** the insmod-time values of these params —
but the params are 0664 and `avc_prot_init` re-reads the globals **every
frame**, so sysfs writes after load take effect immediately. That is the
vendor's own live tuning interface. CORRECTION (found in P2c(2)): in our port
these `module_param` lines sat behind `#ifdef MORE_MODULE_PARAM` which was
NEVER defined — the knobs existed as globals but were NOT exposed until the
P2c(2) commit exposed them (plus the new perf_profile surface).

### V3 hardware skip-decision block (GXL-relevant; compile-time constants)
| Reg | Idx | Value |
|---|---|---|
| HCODEC_V3_SKIP_CONTROL | 0x1f6c | 0x98060010 (skip_en, mv_sad_weight_en, ipred_type_en; f_skip_sad_1=0x60, _0=0x10) |
| HCODEC_V3_SKIP_WEIGHT | 0x1f70 | 0x00080010 |
| HCODEC_V3_L1_SKIP_MAX_SAD | 0x1f71 | 0x00000006 |
| HCODEC_V3_L2_SKIP_WEIGHT | 0x1f72 | 0x02500003 |
| HCODEC_V3_MV_SAD_TABLE | 0x1f73 | 64-entry `v3_mv_sad[]` (step-wise MV SAD costs) |
| HCODEC_V3_IPRED_TYPE_WEIGHT_0/1 | 0x1f78/9 | 0x08042818 / 0x0C08040C |
| HCODEC_V3_LEFT_SMALL_MAX_SAD | 0x1f7a | 0x00400000 |
| HCODEC_V4_FORCE_SKIP_CFG | 0x1f7b | (qp<<26)\|(qp<<20)\|(5<<16)\|(6<<12) — QP-coupled |

### IE pipeline knobs
| Reg | Idx | Value |
|---|---|---|
| IE_ME_MODE | 0x1ace | 0x0C (pipeline_block=12, pixel_mode=0) |
| IE_REF_SEL | 0x1acf | 0 (single ref) |
| IE_ME_MB_TYPE | 0x1acd | IDR: I4MB(9); P: (SKIP_RUN_AUTO=0xffff<<16)\|(AUTO=0xf<<4)\|0xf |
| FIXED_SLICE_CFG | 0x1ad5 | 0 (module param `fixed_slice_cfg`, live) |
| HCODEC_QDCT_ADV_CONFIG | 0x1f34 | 0x3F6C577F (intra knobs: ie_I16_enable, detect_I16_from_I4, ie_done_sel=3 "fastest when waiting", force_mb_skip_run_when_intra, …) |
| HCODEC_VLC_ADV_CONFIG | 0x1d25 | 0x33E |

## What our port hardcodes vs the vendor (the P2c(1) answer)

**Nothing extra.** Our port is value-identical to the vendor GXL binary on the
whole ME parameter surface. The only gap vs a full vendor system is that our
V4L2 wrapper never uses the ADJUSTED_QP_FLAG delta channel, so the three
mode-decision weights (0x520/0x655/0x560) are pinned at defaults — same values
the vendor kernel uses unless its userspace library tunes them per stream.

## P2c(2) tuning surface, ranked by expected fps leverage

1. **me_sad_enough_01/23, me_mv_merge_ctl, me_sad_range_inc, me_step0_close_mv**
   — already sysfs-live per-frame, zero code change. Raise SAD-enough thresholds
   → earlier ME break-out.
2. **ADV_MV_CTL0/1** — the 4x4x4/8x8 partition weights (0x3000/0x240) and
   `large_*` bits are the classic 1080p-time eaters; disabling sub-8x8
   partitions is the biggest single ME-time lever (quality cost: inter
   partition flexibility). Compile-time today → needs a `perf_profile` param.
3. **IE/ME weights (0x520/0x655/0x560)** — inter/intra bias; plumb through a
   module param (or the existing ADJUSTED_QP_FLAG delta path).
4. **V3 skip thresholds** — more aggressive skip (raise V3_FORCE_SKIP_SAD_0/1,
   L1_SKIP_MAX_SAD) → more MBs skipped without full ME. Compile-time today.
5. **ie_pipeline_block (12)** — semantics opaque (ucode-side), low confidence,
   test last.

Recommended shape: one `perf_profile` module param (0 = vendor defaults) that
overrides the globals/consts at the same points InitEncodeWeight does, so the
sweep matrix runs over sysfs without rebuilds.

## P2c(2) SHIPPED (2026-12-09 20:45) — perf_profile + live knob surface

Implemented exactly as recommended: `perf_profile` (0..3, applied at init
inside InitEncodeWeight — switch by reload or by writing the individual knobs),
plus 16 live 0664 params: adv_mv_ctl0/1, me_skip_line, me/i4/i16 weight
offsets, v3_skip_sad_0/1/2, v3_l1_skip_max_sad, and the five me_* early-stop
globals (previously dead-coded behind MORE_MODULE_PARAM).

Presets (cumulative): P1 = SAD early-stop (enough_01 0x4000->0x8000,
enough_23 0x20011->0x40022, merge min_sad 0x80->0x100); P2 = + sub-partition
search off (adv_mv_ctl0 0xC2403000->0x02403000, ctl1 bit15 cleared);
P3 = + aggressive V3 skip (sad_0 0x40, sad_1 0x180, sad_2 0x400, l1_max 0x18).

Profile-0 neutrality control-proven: pre/post ko same-content sizes
6,134,412 / 6,117,501 / 6,134,433 B (testsrc2 run-to-run jitter ±17 KB).

## P2c(3) sweep-1 (testsrc2 1080p, 4M, g30, encoder-only)

| Profile | steady fps | wall 100f | size 100f | PSNR 100f |
|---|---|---|---|---|
| P0 vendor | 44 | 3.815 s (26.2 fps) | 2,026,443 | 32.34 dB |
| P1 | 55 | 3.503 s (28.5) | 1,980,902 | 32.30 |
| P2 | 54 | 2.812 s (35.6) | 1,839,935 | 32.66 |
| P3 | **63** | 2.623 s (38.1) | 1,701,895 | **36.17** |

P3 beats the P2c stretch target (60 fps) in steady state on the HARD content
with PSNR +3.8 dB and 16 % smaller output — the aggressive V3 skip converts
noisy MBs into skips (cheaper AND smoother at fixed budget). No hangs across
all profile runs; one unrelated non-deterministic insmod hang (watchdog
recovered, see ROADMAP worklog). Open for sweep-2: testsrc (simple) content
matrix, 300f bench, best-2 -> 9000f soak gate (note: PSNR>=40 gate must be
checked on testsrc, where P0 sits ~51-65 dB).
