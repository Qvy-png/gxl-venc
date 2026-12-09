# GXL HCodec H.264 Encoder — Unattended Work Roadmap

Source of truth for the `enc-work-loop` cron job. Each tick: read this file, do ONE
bounded step, update the checklist + worklog, commit. Full technical state lives in
the `gxl-hcodec-enc-port` skill; this file is the task list + progress log.

Board: **aml-p295-test @ 192.168.1.174** (wifi fallback .178), kernel 7.2.15-edge-meson64 (extlinux l0).
HEVC decoder work lives on the WALL PANEL (.104, aml-q96x-rouge) — never touch .104 from this loop.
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

## Current position (2026-12-09 08:40)

- **BISECT RESOLVED — bench healthy, instrumentation was the hang.** Clean 23d5508 ko passed
  smoke TWICE today (47.4 dB PSNR, board survived); every instrumented build hard-hung during
  encode, recovered by systemd's 60 s watchdog (no power cycle needed since the morning one).
- Hang mechanism, in layers (each fix was necessary but not sufficient):
  1. pr_info inside `spin_lock_irqsave` in avc_poweron → replaced with ktime stamps + print after unlock. STILL HUNG.
  2. pr_info inside `enc_isr` (hard-IRQ, mailbox_2) → removed. STILL HUNG.
  3. Process-context printk in the encode hot path ALSO hangs this board (shocking but proven:
     reduced-instrumentation build hung, clean build passed minutes later). FINAL DESIGN:
     `trc()` ring buffer (static 8 KB, spinlock-guarded vsnprintf, ZERO console I/O in hot path),
     dumped once at rmmod via `trc_dump()`. This build PASSES smoke + yields full stage data.
- **P BREAKTHROUGH (from first ring-buffer trace, 30x 640x480):** per-frame breakdown
  `sc 178ms | hw 8ms | post ~2ms | tot 188ms` (medians, trace-2026-12-09-smoke.txt).
  The stall is the `sc` segment = `amvenc_avc_start_cmd()` → `need_reset` path (enc_isr sets
  need_reset every frame) → `amvenc_stop()` busy-polls `HCODEC_IMEM_DMA_CTRL & 0x8000`
  (ucode IMEM DMA busy) with timeout `jiffies + HZ` = **1 second**, not 1 jiffy. Bit clears
  after ~170-200 ms → that IS the per-frame overhead. HW encode itself is only 8 ms @480p
  (and 20-24 ms @1080p) → fixing sc unlocks ~30+ fps at 1080p.
- **Next step:** finer trc() stamps inside the need_reset block (amvenc_stop vs avc_prot_init)
  to confirm the poll loop is the whole 170 ms; then investigate WHY IMEM DMA busy stays set
  after frame completion (candidate: ucode re-fetch after MPSR/CPSR=0 halt; candidate fix:
  skip full stop+reinit per frame — use amvenc_avc_light_reset path, or only poll when
  reload_flag set). Board is healthy & module unloaded; HEVC-safe.
- Harness fixes this tick: enc-smoke.sh now `rm -rf $OUT` first (stale bitstream caused a
  false PASS once); kmsg forensics must use `cat /dev/kmsg` (tail -f stdio-buffers to a
  pipe and loses everything on hang).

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
  (module rmmod'd) for HEVC work. Next tick: sub-stamps inside need_reset block, then fix.