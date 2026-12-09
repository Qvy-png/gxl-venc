# GXL HCodec H.264 Encoder — Unattended Work Roadmap

Source of truth for the `enc-work-loop` cron job. Each tick: read this file, do ONE
bounded step, update the checklist + worklog, commit. Full technical state lives in
the `gxl-hcodec-enc-port` skill; this file is the task list + progress log.

Board: **aml-p295-test @ 192.168.1.174** (wifi fallback .178), kernel 7.2.15-edge-meson64 (extlinux l0).
HEVC decoder work lives on the WALL PANEL (.104, aml-q96x-rouge) — never touch .104 from this loop.
LIVE JOURNAL: append one line per meaningful action to /home/qvy/work-journals/enc.log
(`echo "$(date +%H:%M) <action + key number>" >> ...`) — a forwarder relays to the user live.
Session `20261208_210103_fbed1e` ("Access TV box at .174") is SUPERSEDED by this loop.

## Completion criteria ("encoder fully supported")

- [ ] **P — Performance**: root-caused per-frame submission stall, fixed. Target: ≥25 fps
      sustained 1080p (300+ frames, no hang), or a measured, root-caused ceiling documented
      with evidence. Known: HW wait 20-24 ms/frame (~45 fps capability), proctime 250-740 ms,
      loopgap 5.5-33 s, overall 3.3-4.5 fps. Suspect: add_request→device_run handoff.
- [ ] **RC — Rate control**: actual bitrate within ±25% of `-b:v` at 1M/4M/8M on 10 s clips
      (current: QP-driven CBR, 5.6x overshoot at 1M, 1.17x at 8M).
- [ ] **S — Stability**: 5 consecutive 1080p encodes, zero hangs/wedges; rmmod/insmod cycle x5
      clean; HCODEC-wedge recovery either fixed in code or documented as power-discharge-only.
- [ ] **C — Code**: working tree committed, debug instrumentation removed or behind a param,
      checkpatch-clean series ready for upstream (posting = user decision, NOT unattended).
- [ ] **R — Report**: README updated with final measured numbers + known limitations.

User is unreachable ("I can't attend anything. Just get it to work."). So: ZERO questions,
ZERO approval requests — decide autonomously within the safety rules and keep working.
Never do (regardless): boot-kernel/extlinux switches (6.18 validation), posting to
lore/forgejo/upstream, touching the wall panel .104 or any other board. List these as
follow-ups in the final report instead of asking. Done = working encoder on 7.2 (P/RC/S/C/R).

## Current position (2026-12-09 09:20)

- **SUB-STAMP RESULT — IMEM-poll theory REFUTED; root cause = per-access bus stall.**
  seg-accumulators (perf-instrument branch) measured over 30x 640x480 smoke (board
  survived, PSNR 47.66 dB avg / Y 48.75, 285 KB, ko md5 2e8a55f4):
  `n=32 stop_poll=2.6ms stop_pulse=5.7ms reinit=31ms protinit=106ms assit=0.8ms`
  (averages divided by stop-calls n; prot_init ran 30x → true avg ~113ms).
  The IMEM DMA busy bit clears in ~2.6 ms — NOT the 170 ms suspected. Instead EVERY
  HCODEC register access costs ~420-500 us, consistent across all four segments
  (time ∝ access count). avc_prot_init has zero loops/delays — it is ~250 plain
  writels, so the cost is in the bus/bridge, not the code.
- **New prime suspect: HCODEC block clock / bridge wait-states.** Candidates:
  (a) HDEC_L6 clock (HHI byte 0x1e0) mux/div gives a too-slow block clock;
  (b) block half-powered (MEM_PD/ISO state) forcing bridge wait states;
  (c) RISC ucode bus arbitration while halted in MPSR/CPSR=0 state.
  NEXT TICK: direct latency measurement — tight loop of N WRITE_HREG/READ_HREG with
  ktime, dumped via trc at rmmod; read back HHI 0x1e0 + 0x174 state while module loaded;
  then try raising HDEC_L6 parent (fclk_div3 → higher) and re-measure. If clock fix
  lands, sc collapses to ~ms and 30+ fps @1080p unlocks without touching the
  need_reset-per-frame design.
- Fallback fix (if per-access latency is intrinsic): avoid full stop+reinit+prot_init
  per frame — enc_isr sets need_reset every frame; a light_reset path (amvenc_avc_light_reset
  exists, used on error path) would cut ~330 accesses/frame to ~20.
- Harness note: PSNR must be computed in YUV domain with correct -pix_fmt nv12 INPUT
  (RGB png compare gave bogus 4.4 dB; proper raw compare gave 47.66). enc-smoke-seg.sh
  in scratch has the fixed recipe. trc ring overflows at 30 frames with per-frame lines
  → aggregate-into-statics pattern is the right one for repeated per-frame data.

## Worklog (append-only, newest last)

- 2026-12-08 22:30 — Roadmap created; loop set up. Phase-1 encode works (47.7 dB PSNR),
  IRQ fix committed; instrumentation WIP uncommitted & unbuilt. Starting at P (performance).
- 2026-12-09 07:20 — Built instrumented ko (podman, direct ro-mount vs rouge worktree —
  no cp -a needed). Deploy #1: insmod clean, encode hung board ~1 min in, watchdog rebooted
  it (recovered). Deploy #2 (re-armed WD, detached encode + host-side polling): board
  hard-hung again — ssh dead, UART silent both ports, watchdog did NOT fire → NEEDS PHYSICAL
  POWER CYCLE (unplug 30-60 s). Bench-degradation evidence: spontaneous overnight reboot,
  .178 WiFi dead, two hangs on printk-only diff vs last-known-good. Committed instrumentation
  (encoder.c/h: amvenc_pow/amvenc_stg/proctime/loopgap traces) + .gitignore *.cmd.
  Review found pr_info inside avc_poweron spin_lock_irqsave = self-hang candidate.
  Next: after power cycle, BISECT clean-23d5508 build vs instrumented before any more P work.
- 2026-12-09 08:40 — BISECT (post power-cycle, board up 43 min, healthy): clean 23d5508 ko
  built via git worktree ~/Code/gxl-venc-bisect + podman ro-mount recipe → smoke PASS
  (30f 640x480, 285 KB, PSNR 47.4 dB YUV-domain, board survived). Bench exonerated.
  Fixed layer 1 (spinlock printks → ktime stamps, print post-unlock) + rebuilt → STILL HUNG
  on smoke (watchdog recovered). Found layer 2: pr_info("amvenc_isr: enter") inside enc_isr
  hard-IRQ handler — removed → rebuilt → STILL HUNG. Re-confirmed bench with clean ko #2:
  PASS again minutes later. Conclusion: ANY hot-path console printk hangs this SoC during
  encode. Redesigned instrumentation as trc() ring buffer + rmmod dump (zero console I/O in
  encode path) → smoke PASS + full trace. FIRST P DATA: sc=178ms median vs hw=8ms — stall is
  in amvenc_avc_start_cmd need_reset path, prime suspect amvenc_stop() IMEM-DMA busy spin
  (timeout jiffies+HZ = 1 s). trace-2026-12-09-smoke.txt committed. Board left clean
  (module rmmod'd) for HEVC work. Next tick: sub-stamps inside need_reset block, then fix.- 2026-12-09 09:20 — Sub-stamp tick: added seg_* accumulators (amvenc_stop poll/pulse +
  reinit/protinit/assit in need_reset block, averages dumped at rmmod — per-frame trc lines
  overflow the 8KB ring). Built via podman ro-mount recipe (rootless, no sudo), deployed
  md5-verified, smoke PASS (30f 640x480, 285 KB, PSNR 47.66 dB YUV-domain, board survived,
  module left unloaded). RESULT: IMEM-poll theory REFUTED — poll is only 2.6ms; protinit
  106ms + reinit 31ms dominate, and all segments scale with register-access count
  (~450 us/access). Root cause is HCODEC bus/bridge access latency, not any wait loop.
  Next: direct access-latency probe + HHI clock state readback; try faster HDEC_L6 parent.
