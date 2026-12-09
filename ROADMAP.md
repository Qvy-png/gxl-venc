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

## Current position (2026-12-09 07:20)

- **NEEDS-POWER-CYCLE**: board hard-hung during 2nd instrumented smoke (ssh dead, eth pings,
  UART silent on both ttyUSB0/1, watchdog did NOT fire). Unplug 30-60 s required.
- SUSPECT-BENCH signals this tick: spontaneous overnight reboot (board was up since 21:47,
  booted fresh ~06:45 before this tick), WiFi .178 now DEAD, and TWO hangs with a ko whose
  only diff vs last-known-good (21:23 HEAD build, 47.7 dB smoke PASS) is printk/ktime
  instrumentation.
- Instrumentation WIP now COMMITTED (see worklog). CAUTION found on review: several
  `amvenc_pow:` pr_info lines sit INSIDE the `spin_lock_irqsave` section of avc_poweron —
  synchronous serial-console printk with IRQs disabled is itself a hang candidate.
- Build recipe improvement: ko builds fine directly against the ro-mounted rouge worktree
  (`~/Downloads/aml-x96q-rouge-905l/cache/sources/linux-kernel-worktree/7.2__meson64__arm64`,
  18G — the `cp -a /kw` copy is unnecessary; apt takes ~2 min, build ~1 min).
- **Next step (after power cycle)**: BISECT — build clean HEAD~ ko (instrumentation reverted
  via `git stash`/`git checkout HEAD~1 -- encoder.c encoder.h`... actually instrumentation is
  now committed, so build from tag/commit `23d5508` tree) → arm watchdog → insmod → smoke.
  If clean build ALSO hangs → bench confirmed sick, switch to analysis-only (RC work is
  code-reading; C work is checkpatch prep). If clean passes → strip pr_info from inside the
  spinlock, re-instrument, retry.
- Bench harness for P-verification: `~/.hermes/scripts/bench-enc.sh` (contention-guarded
  resolution ladder + bitrate check; writes /tmp/b_*.mp4 on board). Smoke harness:
  `~/.hermes/scripts/enc-smoke.sh`. Reuse before writing new test scripts.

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