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

## Current position (2026-12-08 22:30)

- Last commit `23d5508`: completion IRQ registered at manager init; instrumentation stripped.
- UNCOMMITTED WIP (from superseded session fbed1e, went idle ~21:44): power-on tracing
  (`amvenc_pow:*`) + per-frame stage timings (`amvenc_stg: ho/sc/hw/post`, `enq_kt` in
  queue item) in encoder.c/encoder.h. **The ko on disk (21:23) PREDATES these edits — the
  instrumented build does not exist yet.**
- Board healthy: up since ~21:47 boot, load 0, meson_vdec loaded, encoder ko NOT loaded,
  firmware blob staged in /lib/firmware/meson/venc/. /tmp is tmpfs: re-scp ko + verify md5
  after every reboot.
- **Next step**: build instrumented ko (podman recipe in skill), arm watchdog, deploy,
  run instrumented smoke (640x480 NV12 30f), read `amvenc_stg` lines → locate the stall
  (ho = queue→pickup latency is the prime suspect for the loopgap).
- Bench harness for P-verification: `~/.hermes/scripts/bench-enc.sh` (contention-guarded
  resolution ladder + bitrate check; writes /tmp/b_*.mp4 on board). Smoke harness:
  `~/.hermes/scripts/enc-smoke.sh`. Reuse before writing new test scripts.

## Worklog (append-only, newest last)

- 2026-12-08 22:30 — Roadmap created; loop set up. Phase-1 encode works (47.7 dB PSNR),
  IRQ fix committed; instrumentation WIP uncommitted & unbuilt. Starting at P (performance).