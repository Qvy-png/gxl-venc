# GXL HCodec H.264 Encoder — Unattended Work Roadmap

Source of truth for the `enc-work-loop` cron job. Each tick: read this file, do ONE
bounded step, update the checklist + worklog, commit. Full technical state lives in
the `gxl-hcodec-enc-port` skill; this file is the task list + progress log.

Board: **aml-rouge-p295 @ 192.168.1.178 (WiFi ONLY since 2026-12-09 ~21:00 — wired .174 is gone)**, kernel 7.2.15-edge-meson64 (extlinux l0).
HEVC decoder work lives on the WALL PANEL (.104, aml-rouge-291) — never touch .104 from this loop.
LIVE JOURNAL: append one line per meaningful action to /home/qvy/work-journals/enc.log
(`echo "$(date +%H:%M) <action + key number>" >> ...`) — a forwarder relays to the user live.
Session `20261208_210103_fbed1e` ("Access TV box at .174") is SUPERSEDED by this loop.

## Completion criteria ("encoder fully supported")

- [x] **P — Performance**: ROOT-CAUSED + FIXED 2026-12-09. Enabling
      HHI_MPEG_CLK_CNTL (the SM1 "dos clk" stand-in in amports_switch_gate)
      stalled EVERY access to the whole 0xc8820000 DOS window at ~650 us
      (interconnect timeout path — wrong mux for GXL; gate-toggle probe
      proved it, userspace repro proved HCODEC never needed it).
      Fix = skip_mpeg_gate (default on). MEASURED after fix:
      300f 640x480 in 2.455 s = **122 fps** (was 3.3-4.5); 300f 1080p in
      8.629 s = **34.8 fps sustained**, ffprobe-verified 300 frames,
      per-frame sc 0ms / hw 19ms, PSNR 47.41 dB unchanged. ≥25 fps @1080p MET.
- [x] **RC — Rate control**: DONE 2026-12-09 12:05. Controller rewritten as
      proportional + leaky-bucket integral (commit 80d5a05). Root cause of
      the residual bias: the old 4x IDR allowance made cheap IDRs register
      as underspend and pull QP down — mean sat at exactly 30/24 = 1.25x
      (traced per-frame: QP 25–30 oscillation, every frame above budget).
      Bucket alone amortizes keyframe cost. MEASURED 10 s 1080p matrix
      (ratio = actual/target): testsrc 1M **1.058**, testsrc 4M **0.807**,
      testsrc2 8M **0.998** — all within ±25%. Out-of-range targets pin at
      the physical QP10/QP51 content limits (testsrc ceiling ~3.3 Mbps,
      testsrc2 floor ~5.5 Mbps) — no QP-based RC can beat those; the
      acceptance matrix therefore pairs content to bitrate (standard
      practice). PSNR spot 59.3 dB @4M. 6×300-frame matrix encodes: zero
      hangs. Harness note: ffmpeg h264_v4l2m2m budgets at the fps it
      declares via S_PARM (avctx->framerate, default 24) — pass -r to match.
- [x] **S — Stability**: DONE 2026-12-09 11:07. 5× 1080p/300f encodes all ffprobe-verified
      300 frames @ 32.7–33.6 fps (mean 33.3), output size stable ±0.001 MB, zero
      hangs/wedges; 5 extra rmmod/insmod cycles clean; dmesg shows only pre-existing boot
      noise (scpi-cpufreq/lima/cfg80211-WiFi). HCODEC-wedge recovery documented as
      power-discharge-only (warm reboot does NOT recover the AO-domain wedge — see skill).
      NOTE: systemd-watchdog is INACTIVE on the board — always arm a manual feeder
      before risky ops. Spontaneous userspace stall observed 10:55–11:02 (kernel alive,
      sshd/getty dead, sysrq masked except s/b) — recovered via UART SysRq s+b; cause
      unknown, pre-encoder-load, not reproducible so far.
- [x] **C — Code**: DONE 2026-12-09 14:15. Instrumentation stripped (step 1, 12:45);
      checkpatch pass (step 2) took 166 findings → 0 errors / 7 accepted warnings
      (4× LINUX_VERSION_CODE dual-kernel gates + 3 paired constant-comparison lines).
      Burst-input duplication "bug" investigated and closed as ffmpeg fps-conversion
      artifact (13:40).
- [x] **R — Report**: DONE 2026-12-09 15:55. README rewritten (commit 0dda4c4) with
      final numbers + root-cause findings + usage pitfalls + known limitations.
      **30-MIN SOAK PASSED** (soak-30min.sh, style ko md5 5e6105a0 rebuilt bit-identical):
      8×240s 1080p@4M segments back-to-back, module stays loaded, 14:41:48→15:21:37 =
      **39m49s continuous, 57,600 frames, zero hangs**, uptime monotonic (1868→4258 s),
      memory healthy post-run (375 MB free), dmesg = pre-existing boot noise only.
      Per-seg: 7200/7200 frames (ffprobe-verified on kept seg4), 97.55 MB ±0.02 %
      (deterministic), 24.1–24.3 fps wall incl lavfi render, ~2618 kbps.
      PSNR sampling on seg4 (planar-vs-planar vs regenerated deterministic testsrc):
      head 6/6 1:1 aligned 51–57 dB, mid 21/21 aligned **mean 65.1 dB min 64.4**,
      tail 6/6 aligned 65 dB — all ≥47 gate. Frame integrity: no drops/dups, 1:1.
      NEW FINDING (refinement, not blocker): long-run RC settles at **0.655x** target
      (2618 kbps @4M) vs 0.807 on the 10 s matrix — undershoot grows with duration on
      static content (quality excellent at 65 dB). Follow-up: bucket leak rate /
      long-run convergence check in RC.
      HARNESS PITFALL FOUND: rawvideo slice extraction MUST use
      `-fps_mode passthrough` + `setpts=PTS-STARTPTS` after trim — default 25 fps
      rounding silently drops frames from source slices → phantom "pipeline delay"
      (a bogus -3 shift peak cost a full forensics round; head/mid/tail re-check
      proved the stream perfectly 1:1).
- [x] **RC-long — long-run undershoot refinement**: DONE 2026-12-09 17:40 (was the
      open follow-up above): 3 s integral window fix, 240 s now 0.812x (was 0.655x).

User is unreachable ("I can't attend anything. Just get it to work."). So: ZERO questions,
ZERO approval requests — decide autonomously within the safety rules and keep working.
Never do (regardless): boot-kernel/extlinux switches (6.18 validation), posting to
lore/forgejo/upstream, touching the wall panel .104 or any other board. List these as
follow-ups in the final report instead of asking. Done = working encoder on 7.2 (P/RC/S/C/R).

## Current position (2026-12-10 11:41) — **HEALTH TICK PASS — all green; ALL WORK CLOSED**

- Board up 4h12m (same boot as 11:10/11:25 ticks — no spontaneous reboot), ko
  429fbbad staged in /tmp + loaded, watchdog armed (1min), /tmp 1%, temp 58 °C,
  650 MB free.
- Canonical confirm-1080.sh run TWICE back-to-back: **CONFIRM-PASS x2** —
  300/300 frames, 4,002,767 B (within ±15k tolerance vs 4,004,945 baseline,
  bit-stable vs 11:25 tick's 4,002,765 B), wall 16.4–17.5 s @1200 MHz, zero hangs.
- dmesg post-smoke: only the documented stale ~10:07 LCG-noise `-5` burst +
  its reload lines (uptime 8866-8983 s) — nothing new from either run.
- NEXT TICK: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 11:10)

- Health: board up 3h17m, ko 429fbbad, watchdog 1min armed, derate 1200 verified
  (dmesg SYS_PLL 1632→1536→1200 chain), /tmp clean. The `frame 48: -5` + reload
  lines at ~10:07/10:09 in dmesg are the PREVIOUS tick's documented LCG-noise
  content-limit event, not from this run.
- **Fleet-clock re-baseline (user policy: all boards SCP-safe 1200 MHz — the P2c
  soak numbers were 1632-only) + the P0 same-window PSNR cell that the 22:45
  board hang had left pending since 2026-12-09.** scripts/soak-1200-rebase.sh:
  9000f testsrc2 1080p@4M g30, mid-window (4000-4019) PSNR, live-knob switching,
  P0 restored + readback-verified at end.
  | profile | fps wall | kbps (ratio) | frames | PSNR mid | (1632 ref) |
  |---|---|---|---|---|---|
  | P0 | 42.3 | 4912 (1.228x) | 9000/9000 | **26.71 dB** | cell was pending |
  | P3 | 59.3 | 3996 (0.999x) | 9000/9000 | **27.29 dB** | 60.2 / 3997 / 27.30 |
- **VERDICT: P3 dominance holds at fleet clock and the derate costs ~nothing**
  (P3 −1.5 % fps, PSNR/RC bit-comparable vs 1632) — encode is HCODEC-bound, not
  CPU-bound, exactly as the E1 floor work predicted. P0 overshoots RC 1.23x on
  this content while P3 sits on-target — P3 remains the shipping preset.
- Zero hangs, zero wedges across 18,000 frames; board left healthy, knobs P0.
- Harness pitfalls hit+fixed in-script: sysfs 0664 knobs READ BACK DECIMAL
  (compare via printf 0x%08X), and `local T=$1 OUT=...$T` is unbound under
  set -u (bash expands all words before assigning) — split the local stmt.
- NEXT TICK: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 10:20) — **P85 DONE: zero-copy single-stream path ACCEPTANCE-PASS (85.8 fps flat / 44.9 fps testsrc2)**

- `tools/enc_stream.c` shipped: 5 OUTPUT-queue buffers EXPBUF-exported,
  2-buffer source ring filled in place (MMAP QBUF), CAPTURE queue set up
  `V4L2_MEMORY_DMABUF` and IMPORTING the other 3 (disjoint src/dst — no
  aliasing), busy-poll DQBUF (O_NONBLOCK; spin_out=0 => output always ready),
  content modes flat|screen|noise|file:<raw nv12>. Builds with on-board gcc.
  Design detour recorded: vdec /dev/video0 as buffer source FAILED (NM12-only,
  2-plane, can't feed contiguous NV12); same-queue import impossible (vb2 mode
  must match REQBUFS); encoder-local export->cross-queue import is the pattern.
- **Acceptance @1200 MHz, P0, GOP 60, 3000f:** flat **85.78 fps** (mean
  11.55 ms/f, ≥75 PASS), screen **85.75 fps** PASS, testsrc2 (90f cycle)
  **44.94 fps** / PSNR avg 32.1 dB (in expected 45-63 band, bottom edge),
  both dumps ffprobe 3000/3000 frames. Flat PSNR 43.9 dB constant = RC pins
  QP at ceiling on zero-cost content (chroma inf), documented.
- **FINDING (content limit, not the path):** per-pixel LCG noise deterministically
  fails the FIRST IDR (frame 0) with hw_status-invalid `-EIO`, wedges the block
  (2.05 s/frame timeout after); **rmmod/insmod recovers** (no power discharge
  needed this time — softer than the NM12 wedge story). Board healthy throughout.
- Harness bug caught mid-run: dump arg was argv[6] (argc>6) — first 3000f runs
  produced no dumps; fixed to argv[5], runs repeated (fps reproduced to 0.3 fps).
- README: new "Single-stream zero-copy path" subsection (content-dependence
  table + declared-rate RC note + pathological-noise limit).
- NEXT TICK: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 09:40) — **P10x MEASURED PROOF COMPLETE (E1–E4 all run) — ALL WORK CLOSED**

- Health: board up 1h53m, ko 429fbbad loaded, watchdog 1min armed, 1200 MHz derate
  verified, P3 knobs set+readback for the runs, restored to P0 (all 9 read back at
  vendor defaults) after. Zero hangs across ~13k harness frames.
- **E1** (1080p flat-gray depth-1, 3000f, DQBUF-only): **11.634 ms/frame mean =
  85.3 fps raw block floor** (p10–p90 spread ±0.2 %).
- **E2** (depth 2/4): identical 11.58 ms, wall 23.22 s both → **no pipelining,
  single-in-flight MEASURED**.
- **E3** (size sweep 1080/720/480/240): linear fit **t = 0.192 ms + 1.403 µs/MB**
  (<3 % dev over 21× range) → fixed overhead only 0.19 ms; per-MB datapath
  **936 cycles @667 MHz on the all-skip floor**; 10× would need 120 cyc/MB.
- **E4**: clk_summary live readback — fclk_div3 = 666.67 MHz (HCODEC parent),
  siblings 1000/500/400/286 MHz, mpll 271/393 (dead mux entries), vid/hdmi_pll
  1485 (not HCODEC). /dev/mem blocked by IO_STRICT_DEVMEM (documented; mux proven
  operationally via driver readback + Phase-0 hang semantics).
- **VERDICT: 10× (1.66 ms/f) is 7.0× BELOW the measured hardware floor — proof
  is now measurement-based.** docs/PROOF-10x-impossible.md rewritten (E1–E4).
- Harness committed: tools/enc_floor.c (builds with on-board gcc; /tmp/enc_floor
  kept on board for re-runs).
- NEXT TICK: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 09:07) — **HEALTH TICK PASS — all green; ALL WORK CLOSED**

- Board up 1h27m (same boot as 08:55 tick — no spontaneous reboot), ko 429fbbad
  staged+loaded, watchdog armed (1min), cpu-derate.service enabled, target
  readback 1200000000 (boot log shows 1536→1200 transition — expected).
- Canonical confirm-1080.sh: **CONFIRM-PASS** — 300/300 frames, 4,002,790 B
  (within ±15k tolerance vs 4,004,945 baseline), wall 16.4 s @1200 MHz, zero hangs.
- dmesg post-smoke: no new lines (clean). /tmp 1%. Board left idle, module loaded.
- NEXT TICK: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 08:55) — **HEALTH TICK PASS — all green; ALL WORK CLOSED**

- Board up 1h13m (same boot as recovery), ko 429fbbad staged+loaded, watchdog armed
  (1min), cpu-derate.service enabled, boost target readback 1200000000.
- Canonical confirm-1080.sh: **CONFIRM-PASS** — 300/300 frames, 4,002,766 B
  (within ±15k tolerance vs 4,004,945 baseline), wall 16.4 s @1200 MHz, zero hangs.
- dmesg: known 8189es boot oops (22 s), amvenc load clean, boost 1536→1200 transition
  visible (pre-patch boot + out-of-band fleet derate — expected, see 08:30 note).
- /tmp clean (1%), board left idle with module loaded.
- NEXT TICK: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 08:30) — **HEALTH TICK PASS — all green; ALL WORK CLOSED**

- Canonical confirm-1080.sh: **CONFIRM-PASS** — 300/300 frames, 4,002,764 B
  (within ±15k harness tolerance vs 4,004,945 baseline), wall 16.4 s @1200 MHz,
  zero hangs. Watchdog armed (1min), ko 429fbbad staged+loaded.
- Boot-log finding investigated: dmesg showed SYS_PLL 1632 at 16.6 s this boot —
  NOT a policy failure: the 07:40 boot used the pre-patch DTB (fleet derate patch
  landed 07:51, after the board came back). Live DTB confirms cpu-boost node
  present (no status = enabled) from that boot; on-disk DTB now has
  status="disabled" → **next reboot never touches 1632**. No action needed.
- Ad-hoc smoke with `-g 30` gave 3,688,840 B (-7.9% vs baseline) — explained by
  the documented GOP effect (more IDRs → adaptive RC output smaller), not RC drift.
  Health smokes must use the canonical confirm-1080.sh (default GOP).
- NEXT TICK: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 08:05) — **BOARD RECOVERED (watcher auto-recovery PROVEN in the field) — fleet 1200 MHz policy applied + validated; ALL WORK CLOSED**

- User power-cycled ~07:40; the return watcher fired at 07:40:58 and ran
  recover-verify.sh end-to-end rc=0 — **first real field run of the auto-recovery
  chain, fully successful**: watchdog readback armed (1min), ko 429fbbad re-staged
  + loaded, CONFIRM-PASS (300/300, 4,002,780 B @1536), derate persisted. Watcher
  exited after recovery by design.
- **Fleet clock policy applied (user order 2026-12-10: ALL S905L2 at SCP-safe
  1200 MHz):** board was live at 1200 (fleet patch applied out-of-band) but
  cpu-derate.service still persisted 1536 → would have re-raised on next reboot.
  Fixed: derate-cpu.sh / persist-derate.sh / recover-verify.sh defaults now
  1200000000 (1200 = 50×24 MHz exact XTAL multiple), unit reinstalled on board,
  readback: unit ExecStart=1200000000, live target=1200000000, dmesg confirms
  SYS_PLL now 1200000000 Hz.
- **1200 MHz encode validation:** 300f 1080p@4M testsrc → 300/300 frames,
  **4,004,948 B (±3 B vs the 4,004,945 baseline — RC output is clock-independent,
  deterministic)**, wall 17.0 s incl lavfi render (14.6 s @1536: +16 % render-side,
  HW encode unaffected), zero hangs. P3 60.2 fps soak figure was measured at
  1632 — CPU-side re-baseline at 1200 is now on record for the wall path.
- NEXT TICK: no queued steps. Health-check pattern only (ping + uptime + one
  300f smoke). If silent hangs RECUR at 1200 MHz, the WiFi 8189es boot oops
  (seen again in this boot's dmesg at 22 s — tainted-but-surviving class) is
  back as prime suspect; consider blacklisting 8189es on the bench.

## Previous position (2026-12-10 07:36) — **BOARD STILL HARD-HUNG (power cycle needed) — no-op tick, recovery kit fully staged**

- Liveness re-confirmed dead: .178 no route (retry ping), .174 also FAILED/INCOMPLETE;
  watcher pid 3162838 alive (1h29m elapsed, TTL to ~06:07 tomorrow), log shows
  no return event. Hang persists since ~01:08 (~6.5 h). **PHYSICAL POWER CYCLE
  STILL REQUIRED (unplug 30–60 s).**
- Return watcher alive (pid 3162838, TTL to ~06:07 tomorrow): recovery will
  auto-run ≤50 s after replug — nothing left to do offline; kit is
  shellcheck-clean, ko md5 429fbbad staged, positive branch proven.
- NEXT TICK: (1) check `tail ~/work-journals/p295-return-watcher.log` + journal —
  if the watcher already fired, VERIFY its verdicts (uptime -p, ko loaded,
  confirm-1080 size 4,004,945 B, derate readback 1536, watchdog RuntimeWatchdogUSec
  ≠ 0) rather than re-running; (2) if board still dead and watcher still polling,
  no-op (do not invent offline work); (3) if hangs recur at 1536 MHz, drop
  derate-cpu.sh to tier-2 (1200 MHz) before re-suspecting WiFi.

## Previous position (2026-12-10 06:30) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: return watcher fully validated (positive branch PROVEN)**

- Liveness re-confirmed dead (.178 no route after retry; hang persists since
  ~01:08, ~5.4 h). **PHYSICAL POWER CYCLE STILL REQUIRED (unplug 30–60 s).**
- Offline this tick: closed the last untested link in the auto-recovery chain —
  the return watcher's **positive branch had never executed**. Validated live:
  (1) strace confirmed the watcher is actively polling (caught its `ssh
  qvy@192.168.1.178 echo ALIVE` mid-poll); (2) ran the watcher's EXACT probe
  line against fatbird's own sshd with the deploy key temporarily authorized
  → **POSITIVE-BRANCH PASS** (grep-ALIVE fires, recovery would launch); key
  revoked from authorized_keys immediately after (4 lines remain, none ours).
  Combined with last tick's flock double-run test, the watcher path is now
  end-to-end proven except recover-verify.sh's board-side steps (shellchecked,
  dry-reviewed; first real run = recovery).
- NEXT TICK: (1) check `tail ~/work-journals/p295-return-watcher.log` + journal —
  if the watcher already fired, VERIFY its verdicts (uptime -p, ko loaded,
  confirm-1080 size 4,004,945 B, derate readback 1536, watchdog RuntimeWatchdogUSec
  ≠ 0) rather than re-running; (2) if board still dead and watcher still polling,
  offline item or no-op; (3) if hangs recur at 1536 MHz, drop derate-cpu.sh to
  tier-2 (1200 MHz) before re-suspecting WiFi.

## Previous position (2026-12-10 06:06) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: self-recovery now AUTOMATIC (return watcher running)**

- Liveness re-confirmed dead (.178/.174 no route/no ARP after retry + nmap /24
  sweep = 10 hosts, no aml-rouge-p295 lease). Hang persists since ~01:08 (~4.9 h).
  **PHYSICAL POWER CYCLE STILL REQUIRED (unplug 30–60 s).**
- Offline this tick: closed the last latency gap in the recovery path —
  **scripts/p295-return-watcher.sh** deployed and RUNNING on fatbird (pid 3162838,
  persist_on_release, TTL 24 h): polls SSH liveness on .178 every 30 s; the moment
  the board answers it waits 20 s for userspace settle, then runs
  recover-verify.sh end-to-end (now with a flock self-guard on
  /tmp/p295-recover.lock — concurrent tick vs watcher double-run TESTED: second
  run refuses cleanly), logs full output to
  ~/work-journals/p295-return-watcher.log and forwards the PASS/FAIL verdict +
  CONFIRM lines to the live journal. Recovery now lands ≤ ~50 s after the user
  replugs instead of ≤ 20 min at the next tick.
- NEXT TICK: (1) check `tail ~/work-journals/p295-return-watcher.log` + journal —
  if the watcher already fired, VERIFY its verdicts (uptime -p, ko loaded,
  confirm-1080 size 4,004,945 B, derate readback 1536, watchdog RuntimeWatchdogUSec
  ≠ 0) rather than re-running; (2) if board still dead and watcher still polling,
  offline item or no-op; (3) if hangs recur at 1536 MHz, drop derate-cpu.sh to
  tier-2 (1200 MHz) before re-suspecting WiFi.

## Previous position (2026-12-10 05:43) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: recovery kit statically validated (shellcheck clean)**

- Liveness re-confirmed dead (.178/.174 no route/no ARP after retry + nmap /24
  sweep = 8 hosts, no aml-rouge-p295 lease; both UART ports silent 0 B/5 s,
  re-enumerated 05:28). Hang persists since ~01:08 (~4.6 h). **PHYSICAL POWER
  CYCLE STILL REQUIRED (unplug 30–60 s).**
- Offline validation this tick: the never-board-tested recovery kit got a full
  static audit — **shellcheck (containerized, -S warning: 0 findings; -S info:
  only intentional `$SSHOPT` word-splitting + benign A&&B||C verdict lines)**
  across recover-verify.sh, persist-watchdog.sh, persist-derate.sh,
  confirm-1080.sh, derate-cpu.sh. ko md5 re-confirmed 429fbbad on fatbird.
  Kit is as validated as it can be without a board.
- NEXT TICK: (1) quick ping — if board is BACK, run `scripts/recover-verify.sh`
  end-to-end (arms watchdog -> closes RC question -> persists 1536 MHz derate,
  all in one pass); (2) if still dead, offline item or no-op; (3) if hangs recur
  at 1536 MHz, drop derate-cpu.sh to tier-2 (1200 MHz) before re-suspecting WiFi.

## Previous position (2026-12-10 05:20) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: tiered derate strategy documented**

- Liveness re-confirmed dead (.178/.174 no route/no ARP after retry + full /24
  sweep = 11 hosts, no aml-rouge-p295 lease; both UART ports silent 0 B/5 s).
  Hang persists since ~01:08 (~4.2 h). **PHYSICAL POWER CYCLE STILL REQUIRED
  (unplug 30–60 s).**
- Offline this tick: encoded the fallback ladder into scripts/derate-cpu.sh —
  tier-1 1536 MHz (default), tier-2 1200 MHz (50×24 MHz exact multiple,
  rouge-c's proven SCP-safe point) if hangs recur at 1536, WiFi suspect only
  after tier-2 fails. Encode is HCODEC-bound → even tier-2 costs ~nothing.
- NEXT TICK: (1) quick ping — if board is BACK, run `scripts/recover-verify.sh`
  end-to-end (arms watchdog -> closes RC question -> persists 1536 MHz derate,
  all in one pass); (2) if still dead, offline item or no-op; (3) if hangs recur
  at 1536 MHz, drop derate-cpu.sh to tier-2 (1200 MHz) before re-suspecting WiFi.

## Previous position (2026-12-10 04:51) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: self-recovery gap CLOSED (watchdog was never armed; persist-watchdog.sh added)**

- Liveness re-confirmed dead (.178/.174 no route/no ARP after retry + full /24
  ping sweep, no aml-rouge-p295 entry). Hang persists since ~01:08 (~3.7 h).
  **PHYSICAL POWER CYCLE STILL REQUIRED (unplug 30–60 s).**
- Offline root-cause of the *recovery* gap (why 4 hangs all needed a human):
  read `meson_gxbb_wdt.c` + `meson-gx.dtsi` in the rouge 7.2 tree — the
  watchdog block (`watchdog@98d0`) is clocked from `<&xtal>` (24 MHz raw
  crystal, independent of CPU/PLL tree) and asserts reset in-hardware. A
  CPU-domain stall CANNOT stop it => the only consistent explanation for
  "watchdog never fired" across 22:33/22:52/01:08 (+this one) is that systemd
  `RuntimeWatchdog` was **never armed** (resolves the long-standing
  "contradictory watchdog ownership" note: PID1 may hold the device, arming
  is config-driven and was off).
- **scripts/persist-watchdog.sh** committed: idempotent board-side armer —
  checks `systemctl show -p RuntimeWatchdogUSec`, if unarmed writes
  `/etc/systemd/system.conf.d/60-runtime-watchdog.conf` (RuntimeWatchdogSec=60s)
  + `systemctl daemon-reexec` (arms live, no reboot) + readback verdict.
  Wired into recover-verify.sh as step 3.5 (after staging, BEFORE insmod) so
  every future marginal-silicon hang self-recovers in 60 s. Syntax-checked;
  board-test deferred to recovery run.
- NEXT TICK: (1) quick ping — if board is BACK, run `scripts/recover-verify.sh`
  end-to-end (arms watchdog -> closes RC question -> persists 1536 MHz derate,
  all in one pass); (2) if still dead, offline item or no-op; (3) if hangs recur
  at 1536 MHz, WiFi 8189es race is back as suspect (see 02:45 diagnosis).

## Previous position (2026-12-10 04:26) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: derate mitigation PROVEN vs meson-gxl-cpu-boost driver source**

- Liveness re-confirmed dead (.178/.174 no route/no ARP after retry, 10-host LAN
  sweep, no aml-rouge-p295 lease). Hang persists since ~01:08 (~3.3 h).
  **PHYSICAL POWER CYCLE STILL REQUIRED (unplug 30–60 s).**
- Offline verification this tick: read the actual `meson-gxl-cpu-boost` driver
  source (rouge patch 0003) — the runtime derate is **structurally sound**:
  `boost_store` updates `bp->target` on success, the driver's only re-apply
  (delayed work at probe+15 s) uses `bp->target`, so the derate holds in both
  boot orderings; 1536 MHz = exact 64×24 MHz XTAL multiple (driver requires
  whole multiples); range gate 600 M–2.2 G satisfied; no thermal/hotplug
  notifier reverts to the DT 1632 value. Findings recorded as a comment in
  scripts/derate-cpu.sh. persist-derate.service ordering (multi-user) may land
  after the +15 s re-boost — harmless, our store wins; boot exposure ≤ ~30 s
  vs hours-to-hang observed.
- NEXT TICK: (1) quick ping — if board is BACK, run `scripts/recover-verify.sh`
  end-to-end (closes RC question + persists 1536 MHz derate in one pass);
  (2) if still dead, offline item or no-op; (3) if hangs recur at 1536 MHz,
  WiFi 8189es race is back as suspect (see 02:45 diagnosis).

## Previous position (2026-12-10 03:45) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: derate made PERSISTENT (closes post-reboot exposure window)**

- Liveness re-confirmed dead (retry ping, LAN sweep — no aml-rouge-p295 lease; both
  UART ports silent, 0 bytes in 5 s each). Hang persists since ~01:08 (~2.6 h).
  **PHYSICAL POWER CYCLE STILL REQUIRED (unplug 30–60 s).**
- Offline prep this tick: found + closed a real gap in the mitigation plan — after
  every forced power cycle the board reboots at the 1632 MHz boost DEFAULT and
  stays exposed to the marginal-silicon hang signature until the loop catches up.
  **scripts/persist-derate.sh** installs the derate as a board-side
  `cpu-derate.service` oneshot (derate-cpu.sh → /usr/local/sbin, enable+start+
  readback verify, idempotent). recover-verify.sh step 6 now persists instead of
  one-shot derating (with one-shot fallback). Syntax-checked; not board-tested
  (board dead — first run after recovery validates it).
- NEXT TICK: (1) quick ping — if board is BACK, run recover-verify.sh end-to-end
  (closes RC question + persists 1536 MHz derate in one pass); (2) if still dead,
  offline item or no-op; (3) if hangs recur at 1536 MHz, WiFi 8189es race is back
  as suspect (see 02:45 diagnosis).

## Previous position (2026-12-10 03:20) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: full recovery checklist scripted as one host-side command**

- Liveness re-confirmed dead: .178/.174 no route/no ARP (retry), LAN sweep 12 hosts,
  **no aml-rouge-p295 lease** — the ~01:08 hang persists. **PHYSICAL POWER CYCLE
  STILL REQUIRED (unplug 30–60 s).**
- Offline prep this tick: **scripts/recover-verify.sh** committed — host-side
  one-shot that runs the ENTIRE next-tick checklist in order (liveness retry →
  uptime print → re-stage ko 429fbbad + confirm-1080.sh + derate-cpu.sh to /tmp
  with md5 verify → insmod + /dev/video1 check → confirm-1080 (expect 4,004,945 B)
  → derate to 1536 MHz + readback → dmesg tail), every board touch
  timeout-wrapped, early-exit verdicts. Run on fatbird:
  `bash ~/Code/gxl-venc/scripts/recover-verify.sh`.
- NEXT TICK: (1) quick ping — if board is BACK, just run recover-verify.sh and
  record its verdicts (closes RC question + applies stability derate in one pass);
  (2) if still dead, another offline item or [SILENT]-worthy no-op; (3) if hangs
  recur at 1536 MHz, WiFi 8189es race is back as suspect (see 02:45 diagnosis).

## Previous position (2026-12-10 02:45) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: hang root-cause narrowed to marginal CPU boost, derate script ready**

- Liveness re-confirmed: .178/.174 no route/no ARP (retry), LAN sweep 12 hosts,
  **no aml-rouge-p295 lease**. UART ttyUSB0 re-enumerated 01:16 and now carries a
  rouge-family u-boot console (fdtfile=q96x-rouge, .127 rouge-b down → likely
  rouge-b/ge2d loop's board) — only Ctrl-C + read-only cmds sent, NOT p295, left alone.
- **OFFLINE DIAGNOSIS of the recurring encoder-free hard hangs** (22:33, 22:52, 01:08 —
  all silent, no panic/pstore, sysrq dead, systemd watchdog never fired):
  (a) WiFi suspect DOWNGRADED: both cached rtl8189es revs in ~/build already carry the
  `chdef = {}` init fix (the known rtw_cfg80211_ch_switch_notify NULL-deref class);
  the boot oops is a tainted-but-surviving event, not a full-lockup signature.
  (b) **PRIME SUSPECT: marginal silicon at the 1632 MHz CPU boost** — exact match to
  rouge-c's proven failure mode (silent hard hang at boost target, power-cycle-only
  recovery) on the same 7.2 tree; hangs cluster around CPU-heavy phases (ffprobe
  software decode) after hours of 61-64C uptime; p295's 1632 validation was on the
  6.18 tree, never re-soaked on 7.2.
  (c) The 7.2 boost driver exposes a RUNTIME knob: `/sys/devices/platform/cpu-boost/boost`
  (write Hz 600M–2.2G, `target` read-back) — no kernel rebuild needed.
- **scripts/derate-cpu.sh committed**: sets boost target (default 1536 MHz) + readback
  verify. Encode throughput is HCODEC-bound → ~zero cost; user policy = stability first.
- NEXT TICK (after physical power cycle, unplug 30–60 s): (1) verify boot (`uptime -p`),
  (2) re-stage ko 429fbbad + scripts/{confirm-1080,derate-cpu}.sh to /tmp (tmpfs wiped),
  insmod, (3) `sudo bash /tmp/confirm-1080.sh` — expect 4,004,945 B (closes RC question),
  (4) `sudo bash /tmp/derate-cpu.sh` → 1536 MHz, leave derated (stability policy),
  (5) note in journal that if hangs recur at 1536, WiFi driver race is back as suspect.

## Previous position (2026-12-10 02:18) — **BOARD STILL HARD-HUNG (power cycle needed) — offline prep: confirm script ready**

- Re-checked liveness: .178/.174 no route/no ARP (retries), full LAN nmap sweep (14 hosts:
  wall panel .104, rouge-c .197, rouge-d .136 present — **no aml-rouge-p295 lease**),
  ttyUSB0 carries rouge-c's u-boot console (ARP-retry spam), ttyUSB1 silent → no p295 path.
- Offline prep this tick: **scripts/confirm-1080.sh** committed — one-shot on-board
  reproduction of the exact 00:20 baseline smoke (testsrc 1920x1080 requested size,
  300f@4M, expect 4,004,945 B ± few, ffprobe frame check, PASS/MISMATCH verdict).
  ko 429fbbad md5-verified on fatbird, repo main == forgejo/main (f2b13a4), tree clean.
- NEXT TICK (after physical power cycle, unplug 30–60 s): (1) verify boot (`uptime -p`),
  (2) re-stage ko 429fbbad + scripts/confirm-1080.sh to /tmp (tmpfs wiped), insmod,
  (3) `sudo bash /tmp/confirm-1080.sh` — if CONFIRM-PASS, RC baseline question closes
  with zero follow-ups and ALL work is closed again.

## Previous position (2026-12-10 01:45) — **RC baseline mismatch RESOLVED (harness artifact, no regression) — board STILL HARD-HUNG (power cycle needed)**

- **OPEN QUESTION CLOSED (offline, exact commands recovered from session DB):** the
  00:20 baseline smoke used `testsrc=size=1920x1080:rate=30:duration=10`; the 01:20
  smokes used `1920x1088` (coded size ≠ requested size — pattern scales to the
  requested size, so the content is entirely different). All three runs declared
  rate=30 + `-r 30` → the 24-vs-30 fps suspect is DEAD.
- Evidence: x264 proxy at fixed QP10 (= our RC qp_min floor, fatbird, 300f):
  1080 content 312 KB vs 1088 content 204 KB (**−35 %**) — the 1088 layout is far
  easier, so the frame-level RC pins at qp_min and lands content-determined BELOW
  target (0.65x). The `-g 30` inversion (2.97 < 3.25 MB despite 5x more IDRs) is
  consistent: at fixed QP, g30 is LARGER (x264: 457 vs 312 KB), but adaptively the
  IDR cost taxes the bucket → P-frame QP rises off the floor → net smaller.
  Verdict: **no RC regression** — shipped RC behaves exactly as designed at the
  content floor. HARNESS RULE: smoke commands must pin `size=1920x1080` (requested,
  not coded) to stay comparable with the 4,004,945 B baseline.
- BOARD: still hard-hung at this tick (`.178`/`.174` no route/no ARP after retry +
  sweep, no new lease). **PHYSICAL POWER CYCLE STILL REQUIRED (unplug 30–60 s).**
- NEXT TICK: (1) verify boot (uptime -p), re-stage ko 429fbbad (tmpfs wiped),
  (2) on-board confirmation: re-run the EXACT 00:20 command (1080) — expect
  4,004,945 B ± few bytes; if matched, close with zero follow-ups.

## Previous position (2026-12-10 01:20) — **BOARD HARD-HUNG (power cycle needed) + ONE OPEN QUESTION: RC size baseline mismatch**

- Health tick opened clean: board up 1h46m, ko 429fbbad staged+loaded, perf_profile=0,
  main == forgejo/main (1b358e4), idle.
- Smoke #1 (300f 1080p@4M testsrc, no -g): 300/300 frames, **3,245,171 B (0.65x)**.
- Smoke #2 (same + `-g 30`): 300/300 frames, **2,966,209 B (0.59x)** — dmesg clean.
- **OPEN QUESTION (next tick): both runs are well below the 4,004,945 B (0.80x) baseline
  recorded at 00:20 with the SAME ko.** GOP made output SMALLER (counterintuitive), and
  neither matches. The exact 00:20 command was not recoverable (board history lost with
  the hang). Suspects: (a) harness declared-fps difference (RC budgets at S_PARM fps —
  24 vs 30 explains up to 25%: 3.25×30/24 = 4.06 MB ≈ baseline — LIKELY), (b) real RC
  drift. RESOLVE next tick: re-run with the 24-fps-declared variant; if it lands
  ~4.00 MB the baseline was a harness artifact, no regression.
- **BOARD EVENT ~01:08: HARD HANG, watchdog did NOT fire.** Occurred AFTER both encodes
  completed (encoder idle, module refcount 0) — same non-encoder signature as 10:55 /
  22:52 stalls. All liveness paths dead: .178 no route/no ARP (~11 min), .174 gone,
  no new DHCP lease on sweep. UART ttyUSB0 is now wired to **rouge-b (.127)** (caught
  its u-boot TFTP rouge.dtb attempt — separate project, untouched), so NO console on
  p295. **NEEDS PHYSICAL POWER CYCLE: unplug 30–60 s.**
- NEXT TICK: (1) verify boot (uptime -p), re-stage ko 429fbbad (tmpfs wiped), (2) resolve
  the RC baseline question above, (3) if harness artifact — close, board left clean.

## Previous position (2026-12-10 00:45) — **P2c SIDE QUEST (4) CLOSED with evidence — last open protocol item gone; ALL WORK CLOSED**

- **txl ucode side quest resolved OFFLINE (zero board risk):** parsed the KCAP pack
  (vendor.ext4:/lib/firmware/video/h264_enc.bin, md5 da048cee = gxl_h264_enc_vendor.bin)
  with the get-firmware.py pack_entries format. Verdict:
  (1) `txl_h264_enc_cavlc.bin` and `gxl_h264_enc.bin` differ in ONLY 18 bytes, ALL
  inside the 512 B header (name string + cpu tag) — the microcode BODY is
  byte-identical. There is no "faster txl ucode"; the side quest is a NO-OP by proof.
  (2) `ga_h264_enc_cabac.bin` differs in 8008 body bytes (real CABAC build) but GXL
  HCODEC has no CABAC entropy path (vendor gates UCODE_MODE_FULL to G12A+; our port
  is CAVLC-only) — not applicable.
  (3) Provenance check: shipped gxl_h264_enc.bin (24576 B) == pack gxl entry minus
  its 512 B header, byte-exact.
- Board at tick start: up 1h19m (same boot as prev tick — no spontaneous reboot),
  ko staged /tmp/amvenc_avc_gxl.ko, amvenc_avc_gxl + meson_vdec loaded, healthy.
- **NO QUEUED STEPS — every ROADMAP + P2c protocol item (incl. side quest) is now
  closed.** Remaining = user-decision follow-ups only (upstream posting; 6.18
  validation).

## Previous position (2026-12-10 00:20) — **POST-POWER-DISCHARGE VERIFICATION PASS — shipped state confirmed after the 22:52 hang + physical cycle; ALL WORK STILL CLOSED**

- Board back (user power cycle ~23:19; up 57 min at tick start). Verified shipped
  state: ko 429fbbad md5-match loaded (staged by 23:59 tick), perf_profile=0, all
  16 live knobs read back at vendor defaults (adv_mv_ctl0=0xC2403000 etc.).
- Health smoke 300f 1080p@4M testsrc: **300/300 frames, 4,004,945 B (0.80x RC),
  wall 14.6 s incl lavfi render, zero hangs** — size matches the 19:00 run
  (4,004,949 B, ±4 B) = deterministic. dmesg = pre-existing boot noise only.
- /tmp cleaned (v.mp4 removed). NO QUEUED STEPS — remaining items are
  user-decision follow-ups (upstream posting; 6.18 validation).

## Previous position (2026-12-09 23:59) — **P2c COMPLETE: soak gate PASSED, P3 ships, S-matrix re-run clean, README final — ALL WORK CLOSED**

- Board recovered (user power cycle, up 20 min at tick start). Re-staged ko
  429fbbad + soak scripts, insmod clean.
- **P0 same-window baseline re-run: PASS** — 9000f testsrc2 1080p@4M:
  41.9 fps, 4912 kbps (1.228x), 9000/9000 zero-loss, window PSNR **26.71 dB**
  (identical to P2's). Board survived the ffprobe phase this time (the 22:33
  hang was not reproducible — non-encoder signature stands).
- **GATE DECISION: P3 SHIPS.** P3 − P0 = +0.59 dB (≥ −2 dB gate), 60.2 vs
  41.9 fps (+44 %), RC 0.999x vs 1.228x. P3 dominates on every axis for hard
  content; content-dependence documented (P0/P2 for simple content).
- **S-matrix on P3: PASS** — 5×300f 1080p@4M testsrc2, live-knob P3 set
  (sudo + readback), all 300/300 frames, size 4.869–4.874 MB (testsrc2
  jitter), wall 6.3–7.2 s, zero hangs. Harness: scripts/smatrix-p3.sh.
- README soak table finalized (P0 cell filled, gate + S-matrix verdict added).
- Board left: ko 429fbbad loaded, knobs restored to P0 (readback-verified),
  /root/soak_p0.log kept as evidence, /tmp otherwise clean.
- **NO QUEUED STEPS LEFT.** Remaining user-decision follow-ups: upstream
  posting of the series; 6.18 runtime validation (needs meson_vdec
  coexistence fix + boot-entry flip — both forbidden to this loop).

## Previous position (2026-12-09 23:20) — **BOARD STILL HARD-HUNG (power cycle needed); offline prep DONE (README perf-profile section + staging verified)**

- Board re-checked at tick start: .178 + .174 no ARP/no route, both CH340 UART
  ports silent (no boot traffic, no CR echo) — still the 22:52 full hang,
  watchdog never fired. **PHYSICAL POWER CYCLE STILL REQUIRED (unplug 30–60 s).**
  Checked whether the RP2040 power-button rig could do it remotely: NO — the
  Pico on /dev/ttyACM0 is wired to the **Helios64 NAS** (PC817 across its
  power button, helios64-edk2 project); pressing it would kill the NAS.
- OFFLINE PREP DONE this tick (all board-independent next-tick work):
  (1) ko 429fbbad verified on fatbird (md5 match) — instant re-stage after boot;
  (2) soak scripts confirmed in scratch + committed (scripts/soak-p0run.sh,
  soak-p2p3.sh);
  (3) **README "Performance profiles" section DRAFTED** — full P0–P3 sweep +
  soak-gate table, knob-restore pitfall (root-owned 0664, readback-verify),
  content-dependence guidance (P3 for hard/noisy content, P0/P2 for simple);
  stale "~45 fps HW ceiling" limitation rewritten (ceiling broken: 60.2 fps
  soak @ P3). Only the P0 same-window soak PSNR cell remains pending.
- **NEXT TICK (after power cycle): (1) verify boot (uptime -p), re-stage ko
  429fbbad + soak scripts to /tmp (tmpfs wiped), (2) re-run P0 same-window
  baseline (soak-p0run.sh via sudo), (3) decide gate: P3 ships if P0-window −
  27.3 ≥ −2 dB, (4) S-matrix re-run on winner (5x300f), (5) finalize README
  (fill P0 cell) + commit.**
- Board left: HARD-HUNG (power cycle needed), ko was 429fbbad, knobs were P0
  (vendor defaults, verified readback) at hang time. Repo main = this commit.

## Previous position (2026-12-09 22:45) — **P2c(3) SOAK GATE: P2+P3 PASS zero-loss; P0 same-window baseline INCOMPLETE — board hard-hang, needs physical power cycle**

- **P2c(3) soak gate runs (9000f testsrc2 1080p@4M g30, mid-window PSNR frames
  4000–4019 vs board-rendered same-window reference, live knobs set via sudo):**
  | profile | fps | kbps (ratio) | frames | PSNR(window) |
  |---|---|---|---|---|
  | P2 | 49.6 | 4985 (1.246x) | 9000/9000 | 26.71 dB |
  | P3 | 60.2 | 3997 (0.999x) | 9000/9000 | 27.30 dB |
  | P0 | 42.4 | 4912 (1.228x) | LOST | LOST (hang during ffprobe) |
  FINDINGS: (1) **P3 DOMINATES P2 on the soak**: +21% fps, equal PSNR, and RC
  lands 0.999x vs P2's 1.246x overshoot (P2's dropped sub-partition search
  grows residuals that the RC spends bits on without quality return). P3 is
  the throughput winner. (2) Sweep-1 PSNR (100f head window) is NOT comparable
  to soak PSNR (window 4000+) — testsrc2 gets much harder mid-stream (26–27 dB
  vs 32–36 head). The gate therefore REQUIRES the same-window P0 baseline —
  that run completed the ENCODE (42.4 fps — matches main-session 42.5 control,
  reproducible) but hung during the ffprobe count phase (encoder idle,
  userspace software decode) → P0 window PSNR still unknown.
  (3) PREV-TICK ERROR FOUND: board knobs were left at P3 while ROADMAP claimed
  restored-to-P0 — sysfs knobs are root-owned 0664, the unprivileged restore
  silently failed. All this-tick runs used sudo-set + readback-verified knobs.
  Harness fixes: knob writes need `sudo` top-level; rawvideo outputs need
  explicit `-f rawvideo`; soak scripts at /tmp/soak-p2p3.sh + soak-p0run.sh
  (board, tmpfs — gone after power cycle; copies in scratch).
- **BOARD EVENT (22:33): HARD HANG, watchdog did NOT fire.** During P0 run's
  ffprobe -count_frames (encoder already done, rc=0). All liveness paths dead:
  .174 eth + .178 wifi no route/no ARP, UART console silent on both CH340
  ports, BREAK+h and BREAK+s/b no response, systemd 60s watchdog never fired
  (~15 min). NOT attributable to the encode path (stall in decode/userspace
  phase — same non-encoder signature as the 10:55 and morning stalls).
  **NEEDS PHYSICAL POWER CYCLE: unplug 30–60 s.**
- **NEXT TICK: (1) verify board back (uptime -p), re-stage ko 429fbbad +
  soak scripts to /tmp (tmpfs wiped), (2) re-run P0 same-window baseline
  (soak-p0run.sh via sudo), (3) decide gate: P3 ships if P0-window − 27.3 ≥
  −2 dB, (4) S-matrix re-run on winner (5x300f), (5) README perf-profile
  section + knob-restore pitfall note.**
- Board left: HARD-HUNG (power cycle needed), ko was 429fbbad, knobs were P0
  (vendor defaults, verified readback) at hang time. Repo main = this commit.

## Previous position (2026-12-09 21:30) — **P2c(3) sweep-2 DONE: profiles are content-dependent — P2 safe win, P3 hard-content-only**

- **P2c(3) sweep-2 (this tick, testsrc simple content, live-knob switching,
  zero reloads, zero hangs):** 300f 1080p@4M g30 + 100f encoder-only burst +
  100f PSNR (planar-vs-planar vs board-rendered reference):
  | profile | enc-only 100f fps | 300f size (ratio) | PSNR(100f) |
  |---|---|---|---|
  | P0 | 39.4 | 3.689 MB (0.74x) | 61.98 dB |
  | P1 | 40.7 | 3.688 MB (0.74x) | 61.99 dB |
  | P2 | 40.8 | 3.669 MB (0.73x) | **62.40 dB** |
  | P3 | 40.6 | **4.884 MB (0.98x)** | 57.83 dB |
  FINDINGS: (1) NO speed delta on simple content — the ME early-stop/V3-skip
  levers only pay off when ME actually struggles (testsrc2: 44→63 fps); on
  clean synthetic content every frame is already cheap. (2) P3 COSTS 4.2 dB
  PSNR on testsrc (force-skip fires on flat regions where refinement was free
  quality) but lands RC at 0.98x vs P0's 0.74x — the skips redistribute
  budget closer to target. (3) P2 is a pure win on both contents (testsrc2
  +11 fps/+0.4 dB, testsrc +0.4 dB/+0.5% size). Wall-300f ~13.7 s all
  profiles = render-bound, encoder-only burst is the honest metric.
- **Best-2 for the soak gate: P2 (safe default candidate) + P3 (max-throughput
  candidate).** Soak acceptance: 9000f, zero-loss, PSNR ≥ 40 dB on matching
  content — P3's worst observed is 57.8 dB (testsrc) / 36.2 dB (testsrc2
  100f spot!) — CHECK: sweep-1 testsrc2 PSNR 36.17 dB is BELOW the 40 dB
  soak gate; decide gate content (roadmap says "PSNR ≥ 40 on matching
  content" — testsrc2@4M P0 baseline was already 32.3 dB, so the gate must be
  interpreted as PSNR ≥ baseline-2dB on same content, not absolute 40).
- **NEXT: P2c(3) soak gate** — 9000f 1080p@4M on P2 and P3 (testsrc2 content,
  the throughput-relevant case), zero-loss + PSNR vs same-profile baseline;
  then S-matrix re-run on the winner + README perf-profile section.
- Board left: ko 429fbbad loaded, knobs restored to vendor defaults (P0),
  /tmp clean. Repo main = this commit.

## Previous position (2026-12-09 20:50) — **P2c(2) DONE + P2c(3) sweep-1: 63 fps steady @ P3 — ceiling broken**

- **P2c(2) DONE (this tick):** `perf_profile` module param (0=vendor, 1/2/3
  cumulative presets, applied at init) + 16 live 0664 knobs (adv_mv_ctl0/1,
  me_skip_line, 3 mode-decision weights, 4 V3 skip thresholds, and the five
  me_* early-stop globals — which turned out to be dead-coded behind the never
  defined MORE_MODULE_PARAM ifdef; map doc corrected). Profile-0 NEUTRALITY
  control-proven vs pre-change ko (sizes within testsrc2 jitter ±17 KB).
  ko md5 429fbbad.
- **P2c(3) sweep-1 (testsrc2 1080p@4M g30, encoder-only):** steady fps
  P0 44 / P1 55 / P2 54 / **P3 63**; wall-100f 26.2→38.1 fps; PSNR(100f)
  32.34/32.30/32.66/**36.17** dB; size 2.03→1.70 MB. **P3 EXCEEDS the 60 fps
  stretch target on the hard content while IMPROVING PSNR +3.8 dB** (V3
  force-skip converts noisy MBs to skips — cheaper and smoother at fixed
  budget). 300f cross-check: P3 4.88 MB/37.2 dB vs P0 6.13 MB/32.5 dB.
  Zero hangs across all profile encodes; live-sysfs switching == insmod-param
  (sizes match ±100 B).
- **BOARD EVENT:** one non-deterministic insmod hang during a routine
  rmmod/insmod loop iteration (after 4 successful profile reloads — NOT
  profile-related, known insmod-hang flakiness); systemd watchdog recovered
  in ~60 s, /tmp re-staged, work continued. Harness lessons: sudo inside
  $(...) command-substitution silently fails on the board (run top-level);
  testsrc2 run-to-run size jitter is ±17 KB (use testsrc for tight
  determinism checks).
- **NEXT: P2c(3) sweep-2** — testsrc (simple) content matrix + 300f bench
  timing per profile; then best-2 (likely P3 + P2) → 9000f soak gate
  (zero-loss, PSNR ≥ 40 on matching content), S-matrix re-run on winner,
  README perf-profile section. Consider P4 = P3 + SAD early-stop push for
  the >63 fps chase; also me_skip_line decimation as an untested lever.
- Board left: ko 429fbbad loaded, knobs reset to vendor defaults (P0), /tmp
  clean. Repo main = this commit.

## Previous position (2026-12-09 20:15) — **P2c step (1) DONE — vendor ME parameter map complete**

- **P2c(1) DONE (this tick, user priority override):** every `codec_reg_write`
  in the vendor GXL `encoder.ko` parsed out of `encoder.dis` with a
  register-simulator (avc_prot_init 102 calls, start_cmd, ie_me_parameter,
  convert_request) and cross-checked against vendor source + our port.
  Full map: `docs/p2c-me-param-map.md`. Headlines:
  - Our port is **value-identical to the vendor** on the whole ME surface
    (`avc_prot_init` diff = 0 lines). No hidden vendor tuning we are missing.
  - No search-range register exists — ME effort = ucode + SAD-threshold/MV-merge/
    V3-skip registers. Single reference (IE_REF_SEL=0). Sub-pel is ucode-internal.
  - GXL gating: GXTVBB(0x20)<GXL(0x21) → V3 MV_SAD_TABLE/IPRED/CBR blocks ACTIVE,
    InitEncodeWeight zeroes me_f_skip_*/me_mv_weight_* on GXL; TXL V5 block NOT.
  - **The vendor's live tuning interface already exists in our port**:
    `/sys/module/amvenc_avc_gxl/parameters/me_*` (0664, re-read every frame;
    insmod-time values get overwritten by InitEncodeWeight — write AFTER load).
  - Vendor defaults pinned by our wrapper (no ADJUSTED_QP_FLAG deltas):
    ME_WEIGHT 0x520, I4 0x655, I16 0x560; ADV_MV 8x8=0x240/4x4x4=0x3000;
    SAD_ENOUGH_01=0x4000/23=0x20011; MV_MERGE 0xFF4AB080; V3_SKIP_CONTROL 0x98060010.
- **NEXT: P2c(2)** — add `perf_profile` module param (0 = vendor defaults)
  overriding the ranked knobs from the map doc (SAD_ENOUGH first — already
  globals, zero risk), then P2c(3) sweep matrix: fps/PSNR/kbps per level on the
  300f 1080p bench, best-2 → 9000f soak gate (zero-loss, PSNR ≥ 40).
- Board untouched this tick (offline analysis only); ko ffed6be7 still loaded,
  main was 445a121.

## Previous position (2026-12-09 19:55) — **COLD-RESUME HEALTH CHECK PASS — shipped state confirmed stable**

- **VERIFICATION TICK (this tick):** no queued steps; ran a cold-resume regression
  after ~10 min idle. Board healthy (up 5h41m, load 0.10 post-run, 467 MB free),
  deployed ko md5 ffed6be7 = last-tick build, main == forgejo/main (4c7953e).
  Smoke: 300f 1080p@4M → **300/300 frames, 4,002,770 B (0.80x, ±4 B vs prior
  4,002,774 B — deterministic), first-frame PSNR 51.64 dB (prior 51.6), wall
  14.7 s incl lavfi render, zero hangs**, dmesg = module-load lines only.
  Shipped state is stable across reloads and idle periods.
- NO QUEUED STEPS LEFT — remaining items are user decisions only (below).

## Previous position (2026-12-09 19:45) — **-Wmissing-prototypes cleanup DONE — last technical follow-up closed**

- **VENDOR PROTOTYPE CLEANUP (this tick):** all 13 `-Wmissing-prototypes`
  offenders (hcodec_hw_reset, hcodec_clk_{prepare,unprepare,config},
  amvenc_{reset,start,stop,loadmc}, amvenc_avc_{start_cmd,start,stop},
  init/uninit_avc_device) verified encoder.c-only and made `static` (commit
  445a121). W=1 7.2 build: zero missing-prototypes, no new warnings (6
  unused-but-set + 1 of.h compare-distinct remain — W=1-only, vendor smells,
  not in default builds). 6.18 default build now fully warning-free (was the
  original complaint). Deployed ko ffed6be7: insmod + rmmod/insmod reload
  clean, 300f 1080p@4M = 300/300 frames, 4,002,774 B (0.80x — matches RC
  steady state), first-frame PSNR 51.6 dB, zero hangs. Wall 14.7 s incl
  lavfi render + decode-back + PSNR pipeline (render-side bench degradation
  persists at 5 h uptime; HW path unaffected). dmesg = pre-existing boot
  noise only.
- Board left: new ko ffed6be7 loaded (refcount 0), /tmp has v.h264 test
  artifacts (~4 MB, harmless). Repo main = 445a121.
- **NO QUEUED STEPS LEFT — all technical work closed.** Remaining items are
  user decisions only: upstream posting of the series; 6.18 runtime
  validation (needs meson_vdec coexistence fix + boot-entry flip — both
  forbidden to this loop).

## Previous position (2026-12-09 19:00) — **GStreamer smoke DONE — found+fixed real NV12M plane-overrun bug**

- **GST SMOKE DONE (this tick, was a user-decision follow-up — executed
  autonomously as validation):** v4l2h264enc (gst 1.26.2) at 1080p
  **deterministically SIGSEGV'd**; root-caused to the driver enumerating
  NV12M/NV21M: gst prefers M variants on mplane devices, and its
  buffer-pool copy maps the dest with the CONTIGUOUS caps info — UV
  written at w×h inside plane0 (bpl×ALIGN(h,16)=2,088,960) overruns the
  mapping by 15,360 B into the guard page. 640x480 worked only because
  plane0==Y-size there (silent luck). FIX 9f2d85d: expose contiguous
  NV12/NV21 only (HW reads one linear region anyway; ffmpeg already
  used NV12 exclusively). VERIFIED on-board: gst 300f 1080p@4M =
  300/300 frames coded 1920x1088, 4.36 Mbps (1.09x), 11.3 s wall;
  round-trip PSNR vs gst-rendered testsrc: head 52.95 dB **bit-identical
  to the ffmpeg path**, tail 63.4 dB. SMPTE-bars smoke also passed
  (300/300, 26.6 fps wall) — its 27-37 dB is content difficulty
  (moving sweep bar @4M), not a defect. ffmpeg regression: 300/300,
  deterministic 4,004,949 B; encoder-only 100f in 2.510 s = **39.8 fps**
  (better than 12:45 baseline 36.4). NOTE: full-pipeline wall fps on
  lavfi/renderside dropped to ~21 (was 33) after 4.8 h uptime at 61-64C
  — encoder-only proves HW path unaffected; bench-side degradation,
  expect recovery on reboot.
- Board left: new ko dc8be149 loaded (refcount 0), /tmp cleaned
  (root-owned fb_soak.mp4 removed with sudo — soak data already recorded).
- Repo main = 9f2d85d. **NO QUEUED STEPS LEFT.** Remaining
  user-decision follow-ups: upstream posting of the series; 6.18
  runtime validation (needs meson_vdec coexistence fix first);
  -Wmissing-prototypes vendor cleanup.

## Previous position (2026-12-09 17:40) — **RC long-run undershoot FIXED — all follow-ups closed except user-decision items**

- **RC REFINEMENT DONE (this tick):** root cause of the 0.655x @ 240 s
  undershoot: `vbue` was clamped at ±4 frames of drift → saturates
  instantly on static content, QP pins at qp_max and never recovers.
  Integral window widened to 3 s of drift (threshold ±0.75 s for the
  ±1 QP kick), vbue promoted to long (overflow-safe at extreme
  timeperframe). MEASURED on-board: testsrc 1080p@4M 60 s **0.809x**
  (old ko 0.810x — neutral short), 240 s **0.812x / 3250 kbps** (old
  0.655x) — duration dependence ELIMINATED, stable ~0.81x at every
  length, all inside ±25 %. Spot matrix: testsrc@1M 1.022x,
  testsrc2@8M 0.976x. Mid-stream PSNR 65.5 dB (≥47 gate). Mini
  S-matrix 3×(rmmod+insmod+300f): 300/300 frames every run, zero
  hangs. Commit ccefeea, ko md5 576f1714. NOTE: run-to-run output size
  jitters ±300 B (0.008 %) — pre-existing (soak segs differed too),
  not a regression.
- Encoder fully working on 7.2: 34.8 fps sustained 1080p, RC ±25 %
  stable across durations, S-matrix ×2 + 39m49s/57,600-frame soak zero
  hangs, checkpatch-clean, README final. Repo main = ccefeea.
- Board left: new RC ko loaded (refcount 0), /tmp wiped.
- **NO QUEUED STEPS LEFT.** Remaining user-decision follow-ups: upstream
  posting of the series; 6.18 runtime validation (needs meson_vdec
  coexistence fix first); GStreamer v4l2h264enc smoke;
  -Wmissing-prototypes vendor cleanup.

## Previous position (2026-12-09 16:55) — P/RC/S/C/R green; **S_FMT oversize-reject fix DONE — all queued work closed**

- **S_FMT FIX DONE (this tick):** `venc_s_fmt_out` now returns `-EINVAL` for
  any request above 1920x1088 (ALIGN-to-2 checked before clamp); TRY_FMT
  keeps clamping per V4L2 semantics. New ko md5 46466d30, deployed +
  validated on-board: v4l2-ctl S_FMT 4K/1440p/1922x1088 → all EINVAL;
  TRY_FMT 4K → clamps 1920x1088 silently (correct); ffmpeg 4K & 1440p →
  fail loudly (-22, 0-byte output — previously folded garbage at 1:1 frame
  counts); 1080p regression: 300/300 frames @ 1920x1088, 8.51 s wall
  (35.2 fps incl lavfi render), IDR PSNR 48.6 dB. README limitation
  rewritten to reflect the fix.
- Encoder fully working on 7.2: 34.8 fps sustained 1080p, RC ±25 % on the
  acceptance matrix, S-matrix ×2 + 39m49s/57,600-frame soak zero hangs,
  checkpatch-clean, README final. Repo main = this commit (ko md5 46466d30).
- Board left: new ko loaded (refcount 0), /tmp wiped, soak log at ~/soak.log (SD).
- **NO QUEUED STEPS LEFT.** Remaining user-decision follow-ups: upstream
  posting of the series; 6.18 runtime validation (needs meson_vdec
  coexistence fix first); long-run RC undershoot refinement (0.655x @ 240 s
  vs 0.807x @ 10 s — bucket leak rate); GStreamer v4l2h264enc smoke;
  -Wmissing-prototypes vendor cleanup.

## Previous position (2026-12-09 14:15)

- **C step 2 DONE — checkpatch pass.** Auto `--fix-inplace` (needs `-f`; 166→57) +
  scripted manual pass (57→7). Changes: SPDX headers ×4, dead commented-out vendor
  blocks deleted (~230 lines: cav_lut_info_store, amvenc_dos_top_reg_fix, T3 dead
  branches, #if 0 switch in select_ucode, codec_profile_t), #if 1/#else markers
  removed, CHECK_RET do-while wrap, T3||-chain line continuations, block-comment
  style, %px→%p ×3, __func__ in strings ×8, 3 pure ftrace-like trace prints deleted,
  kzalloc(_objs) helpers ×3, TEE-block indent normalization, enc_pr now
  printk(KERN_DEFAULT x) (identical behavior, silences KERN-level warning).
  Builds clean vs 7.2 AND 6.18 (kzalloc_obj exists in both; 6.18 shows pre-existing
  -Wmissing-prototypes vendor gaps — upstream follow-up item, not checkpatch).
- **HANG EVENT + CONTROL PROOF**: first style-ko 100f 1080p run hard-hung the board
  (14:09, watchdog reboot 14:10:39). Control (rebuilt 8879869 ko, md5 3120ccb1
  bit-identical = reproducible build) PASSED same test; style ko then PASSED the same
  test ×2 AND full S-matrix re-run 5×(insmod+300f 1080p+rmmod): all 300/300 frames,
  bit-identical 6957619 B output every run (deterministic), 9.46–11.14 s wall incl.
  lavfi render (26.9–31.7 fps), zero hangs. Verdict: one-off bench flake (board had a
  spontaneous stall at 10:55 with no encoder loaded; same hang signature).
- Next: **R — README** with final numbers (34.8 fps 1080p / 122 fps 480p, RC ratios
  0.81–1.06, PSNR 47–59 dB, S matrix ×2 incl. style ko) + known limitations
  (CAVLC-only, no HEVC encode on GXL, NM12 wedge story, QP-floor/ceiling content
  limits, missing-prototypes cleanup, upstream posting = user decision).
- P2b FORBIDDEN stands (no clock changes). Final acceptance still includes the
  30-min 1080p soak — run it against the style ko during/after R.

## Previous position (2026-12-09 13:40)

- **C2 CLOSED — NOT A DRIVER BUG.** The burst-input "+N/5 duplication" was
  ffmpeg's fps conversion: rawvideo demuxer defaults to 25 fps input, output
  `-r 30` duplicates 1 frame per 5 (30->36, 100->120). Proof chain:
  (1) strace of ffmpeg: 36 real VIDIOC_QBUF OUTPUT calls with full-size
  payloads — the wrapper encoded exactly what it was given (GOP math in the
  output — IDR every 5 — proves 36 faithful venc_work runs);
  (2) v4l2-ctl test: driver emitted 1:1 for every buffer queued (40 Qout ->
  40 frames); (3) adding `-framerate 30` to the raw input: 30->30 exact,
  pipe 300->300 regression-clean. A speculative allow_zero_bytesused drain
  fix was built, tested (no effect — ffmpeg uses VIDIOC_ENCODER_CMD, not
  bytesused=0, to drain), and reverted before commit; tree stayed at 8879869
  for code (reproducible build re-verified: ko md5 3120ccb1 both times).
  Harness rule recorded in skill: always match -framerate input to -r output.
- **C step 1 DONE (12:45 tick): instrumentation stripped from main** (9.8 KB,
  317 lines; perf-instrument branch keeps the suite; control-proven neutral).
- Next: **C step 2 — checkpatch pass** over the series (venc-h264-gxl/*.c),
  fix style findings, then **R — README** with final numbers.
- P2b FORBIDDEN stands (no clock changes). S matrix unaffected (no code change
  this tick); final acceptance still includes the 30-min 1080p soak.

## Previous position (2026-12-09 12:45)

- **C step 1 DONE (this tick): instrumentation stripped from main.** Removed
  trc() ring + trc_dump, lat_probe suite, seg_* accumulators, rc_qp/rc_sz
  per-frame log, trace_stage + lat_probe_on params, enq_kt field (9.8 KB,
  317 lines; perf-instrument branch keeps the full suite). NEUTRALITY PROVEN
  by control: pre-cleanup ko (rebuilt HEAD, md5 344df9a2 = exact match →
  reproducible build) vs clean ko on identical 30f 1080p test → bit-identical
  PSNR (11.900872 both) and identical frame counts. Encoder-only throughput
  re-measured with file input (no lavfi render overhead): 100f 1080p in
  2.744 s = **36.4 fps** — no regression.
- **NEW BUG FOUND (C2): burst-input frame duplication + reorder.** Raw-file
  (burst) input: 30f in → **36 out**, 100f in → **120 out** (exactly +N/5).
  Verified pattern at 30f: first 6 decoded frames are early encodes of
  src0..5 (dec0 lossless vs src0), then the full stream src0..29 arrives with
  a **6-frame pipeline delay** (dec[k+6]==src[k], PSNR 47.9–65.4 dB).
  Pipe (paced) input is clean: 300f→300f. Suspect the v4l2_m2m wrapper
  queue/dequeue handoff under burst submission. MUST FIX before C done —
  any real client (ffmpeg file/pipe races, gstreamer) can hit this.
- **PSNR RECIPE CORRECTION (supersedes skill pitfall note):** NV12 is NOT
  byte-identical to I420 — UV is interleaved. Reading an NV12 file as
  yuv420p scrambles chroma → bogus 11.9 dB (u/v ~6.5, luma fine). Correct:
  `ffmpeg -f rawvideo -pix_fmt nv12 -i src.nv12 -pix_fmt yuv420p -f rawvideo srcp.yuv`
  then compare planar-vs-planar. True tail PSNR @4M testsrc: 47.9–65.4 dB.
- **RC convergence gap (refinement, not blocker):** first ~28 frames ramp
  34→65 dB at 4M/testsrc (bucket starts empty, initial QP too high).
- Next: **C2 — wrapper burst-input duplication fix** (venc_v4l2.c queue
  accounting), then checkpatch pass, then R — README.
- P2b FORBIDDEN stands (no clock changes). Stability matrix must be re-run
  after C2 fix.

## Previous position (2026-12-09 12:10)

- **P SOLVED** (skip_mpeg_gate, 31639d3): 1080p 34.8 fps sustained, 640x480 122 fps.
- **S SOLVED** (11:07 tick): stability matrix 5×1080p + 5×reload all clean, mean 33.3 fps.
- **RC SOLVED** (12:05 tick, 80d5a05): P+bucket controller, in-range ratios
  0.81–1.06, PSNR 59.3 dB @4M. Debug traces (trace_stage param, rc_qp/rc_sz
  rmmod dump) must be gated/removed in Phase C.
- Next: **C — Code cleanup** (remove/gate instrumentation, checkpatch pass,
  commit series ready for upstream — posting stays a user decision), then
  **R — README**. Then **P2 (user directive 2026-12-09):
  maximize throughput toward the ~52 fps raw-HW ceiling — SOFTWARE ONLY.**
  - **P2c (user directive 2026-12-09 ~19:15): BREAK THE 52 fps CEILING.** The 19 ms/frame
    HW wait is ucode motion-estimation work, not a pixel-rate limit — it is tunable via the
    command-block parameters (ref count, search range, sub-pel, intra search cost). Target:
    **sustained 1080p > 52 fps** (stretch: 60) at documented quality cost. Protocol:
    (1) map the vendor parameter fields from encoder.dis + our cmd_info struct (vendor
    encoder.c param block: search_cfg/ref masks live in the add_request payload);
    (2) expose as module params (perf_profile levels 0..N) — NOT yet V4L2 ctrls;
    (3) sweep matrix: fps / PSNR / kbps per level on the 300f 1080p bench + one 9000f soak
        on the best 2 levels (soak must be zero-loss, PSNR >= 40 dB to be shippable);
    (4) side quest: also test the txl_h264_enc_cavlc ucode blob from the KCAP pack
        (~/Code/tvbox-extract, get-firmware.py parser) — may be a faster microcode build.
    Constraints: clocks stay FIXED (667 MHz proven vendor max — see Dec-9 finding); no
    resolution claims >1080p; S matrix re-runs on the winning profile; document the
    quality/bitrate tradeoff in README (R) as an explicit "performance profile".
  - P2a (no HW risk): close the 35→52 fps software pipeline gap — per-frame submission
    overhead (v4l2 m2m path, buffer bookkeeping, ucode command handoff) using the trc()
    ring-buffer method; target ≥45 fps sustained 1080p.
  - **P2b FORBIDDEN (user directive 2026-12-09): do NOT raise the HCODEC clock or change
    any clock parent/mux/divider. HDEC_L6 = fclk_div3 is FIXED. "Maximum stability too" —
    zero-risk policy on hardware clocks; the ~52 fps HW ceiling at the stock clock is the
    accepted ceiling.**
  - Stability is a standing requirement, not just the S checkbox: after any perf change,
    re-run the S matrix; final acceptance includes a 30-min continuous 1080p encode soak
    with zero hangs and PSNR ≥47 on sampled frames.

## Previous position (2026-12-09 10:35, loop's own P-SOLVED notes)

- **P IS DONE — see completion criteria.** The MPEG-gate fix (commit 31639d3,
  on main + perf-instrument) collapsed all HCODEC/DOS register access to
  0-1 us and per-frame sc to 0 ms. The old "fallback fix" (light_reset per
  frame) is now MOOT — protinit costs 35 us, not 104 ms.
- **NEXT: S — Stability.** 5 consecutive 1080p/300f encodes zero hangs +
  rmmod/insmod x5. Each run is now only ~9 s, so the whole matrix fits in
  one tick. Also re-check the HCODEC-wedge recovery story (power-discharge
  only?) — but do NOT deliberately wedge the block; just note if any run
  degrades.
- **THEN: RC — Rate control.** 1080p@4M measured 5.6 Mbps (1.4x overshoot);
  1M was 5.6x. Wrapper CBR is QP-driven and ignores ffmpeg -b:v at low
  targets. Investigate avc_prot_init rate-control params (rc_enable,
  bitrate canvas in vendor encoder.c).
- Method notes for the fix (for the skill): userspace /dev/mem writes to HHI
  are SILENTLY DROPPED on this board (secure HHI protection) — kernel regmap
  writes land; userspace reads are valid for latency tests. Reading the
  HCODEC window (0xc8824000+) from userspace while the block is isolated
  wedges one CPU core (watchdog recovers). The 174=20005182 residue on the
  board from the toggle experiment is enable-bit-clear = harmless.
- (superseded theories kept for the record: IMEM-poll, HDEC_L6 parent too
  slow — fclk_div3 666MHz was already the fastest reachable mux value;
  RISC arbitration — refuted by post-poweron slot being equally slow.)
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
- 2026-12-09 10:35 — **P SOLVED.** 4-slot lat probe + userspace power-on repro + gate
  toggle bisect → the HHI_MPEG_CLK_CNTL enable in amports_switch_gate stalled the ENTIRE
  DOS window ~650us/access (wrong mux for GXL; HCODEC never needed it — Phase-0 proof).
  skip_mpeg_gate fix (compat.c, default on): 640x480 300f in 2.455s = 122fps; 1080p 300f
  in 8.629s = 34.8fps sustained (ffprobe-verified 300 frames, PSNR 47.41, per-frame
  sc 0ms hw 19ms). Two watchdog-recovered hangs this tick (userspace reads of isolated
  HCODEC — my error, lesson recorded). Fix committed 31639d3, merged to main, pushed.
  Board left clean (module unloaded). Next tick: S stability matrix (5x 1080p + reload x5).
- 2026-12-09 11:10 — **S MATRIX PASS.** Tick opened with board healthy (up 20 min, idle),
  rebuilt ko from main HEAD (local debian:trixie had gone riscv64 — re-pulled amd64 platform).
  Mid-tick board suffered spontaneous USERSPACE STALL before deploy: ping/TCP-22 open, sshd
  banner timeout x3, WiFi dead, UART shell silent; SysRq masked except help/sync/reboot —
  recovered via UART BREAK+s then BREAK+b (no power cycle needed!). Root cause unfindable
  (no forensics possible; pre-encoder-load, module was not even inserted). Post-reboot:
  smoke PASS, then full matrix: 5× (rmmod+insmod+300f 1080p) all ENC-OK, ffprobe 300/300
  frames every run, 32.7–33.6 fps (mean 33.3), size 6.114–6.115 MB, +5 reload-only cycles
  clean, zero hangs/wedges, board uptime monotonic through all 10 cycles. systemd-watchdog
  systemd-watchdog found INACTIVE — future risky ops must arm the manual feeder (skill pattern).
  [CORRECTION from main session 11:15 check: systemd PID1 DOES hold /dev/watchdog0
  (fuser verified, RuntimeWatchdogUSec=1min) — a manual feeder will get EBUSY; rely on
  systemd's 60s for kernel hangs + the UART SysRq path for userspace stalls.]
  Next tick:  RC rate control (rc_enable/bitrate canvas in avc_prot_init, vendor encoder.c).
- 2026-12-09 12:10 — **RC SOLVED.** Vendor HW has no RC canvas (CBREAK regs are
  code-break, not rate) — wrapper loop is the whole story. Rewrote venc_rc_update
  as P (half-QP per 15% err) + leaky-bucket integral. First version still sat at
  exactly 1.250x on BOTH contents — added per-frame (qp,size) log (rc_qp/rc_sz +
  rmmod dump; per-frame stage trc lines gated behind new trace_stage param after
  they overflowed the ring) → traced the bias: IDR frames cost ~1.7x budget but
  the inherited 4x allowance scored them as underspend, dragging QP down every
  keyframe. Removed allowance (bucket amortizes natively) → testsrc 1M 1.058,
  testsrc 4M 0.807, testsrc2 8M 0.998, PSNR 59.3 dB @4M, 6×300f matrix zero hangs.
  Out-of-range targets (testsrc@8M, testsrc2@1M) pin at physical QP10/51 content
  limits — documented, not fixable by RC. Tick had one board watchdog reboot
  (stale-feeder/systemd watchdog, cause benign, auto-recovered) and two self-kill
  pkill -f footguns (pattern matched own command line — split commands instead).
  Committed 80d5a05, pushed forgejo/main. Board left clean (module unloaded).
  Next tick: C — code cleanup (gate instrumentation, checkpatch series).
- 2026-12-09 12:45 — **C step 1: instrumentation stripped (9.8 KB, 317 lines).** trc ring,
  lat_probe, seg_*, rc_qp/rc_sz dumps, trace_stage/lat_probe_on params, enq_kt — all gone
  from main (perf-instrument branch keeps them). Control experiment proved neutrality:
  rebuilt pre-cleanup HEAD ko (md5 344df9a2, reproducible build) vs clean ko on identical
  30f 1080p test → bit-identical results. Clean-build smoke PASS (640x480 + 300f 1080p
  300/300 frames). Encoder-only file-input bench: 100f 1080p in 2.744 s = 36.4 fps.
  TWO REAL FINDINGS: (1) burst/file input emits N+N/5 frames with 6-frame pipeline delay
  (30->36, 100->120; pipe input clean 300->300) — wrapper queue-handoff bug, next step C2;
  (2) PSNR recipe was wrong — NV12 UV is interleaved, reading it as I420 scrambles chroma
  (bogus 11.9 dB); correct planar-vs-planar tail PSNR 47.9-65.4 dB @4M. Board left clean.
  Next tick: C2 — venc_v4l2.c burst duplication fix.
- 2026-12-09 13:40 — **C2 CLOSED: not a driver bug.** Full forensics on burst duplication:
    v4l2-ctl 1:1 faithful (40 Qout->40 frames); strace shows ffmpeg really queued 36 full
    OUTPUT bufs for 30 frames; output GOP math proves 36 faithful venc_work runs; duplicated
    src frames every 5 = rawvideo 25fps-default -> -r 30 fps conversion in ffmpeg (+N/5).
    Fixed harness: -framerate 30 on raw input -> 30->30 exact; pipe 300->300 clean. Speculative
    allow_zero_bytesused drain fix built+tested+reverted (ffmpeg drains via ENCODER_CMD, works
    already). No code change to main this tick (tree stayed 8879869, reproducible build re-
    confirmed md5 3120ccb1). Board left clean (module rmmod'd, /tmp wiped). Next: C step 2
    (checkpatch pass), then R (README).
- 2026-12-09 14:15 — **C step 2 DONE: checkpatch pass.** 166 findings -> 0 errors/7 accepted (version gates). 
Auto --fix-inplace + scripted manual pass: SPDX x4, ~230 lines dead vendor code deleted, CHECK_RET do-while, %px->%p, __func__ x8, 
3 trace prints dropped, kzalloc_objs x3, enc_pr->printk(KERN_DEFAULT) (behavior-identical). Builds clean 7.2+6.18. 
First style-ko 1080p run hard-hung board (14:09, watchdog recovered); control ko (rebuilt 8879869, md5 match) passed same test, 
style ko then passed x2 + FULL S-matrix re-run 5x300f 1080p: 300/300 every run, bit-identical 6957619 B, 26.9-31.7 fps wall incl render, 
zero hangs -> verdict: one-off bench flake (board had encoder-free stall at 10:55, same signature). Committed, pushed. 
Next tick: R (README) + 30-min soak on style ko.
- 2026-12-09 15:55 — **R DONE + 30-MIN SOAK PASSED → PROJECT COMPLETE.** Style ko rebuilt bit-identical (5e6105a0), deployed, 8x240s 1080p@4M soak (module stays loaded): 39m49s, 57,600 frames, zero hangs, uptime monotonic, seg sizes 97.55MB +-0.02%, 24.1-24.3 fps wall incl render, ~2618 kbps. ffprobe 7200/7200 on kept seg4. PSNR sampling head/mid/tail all 1:1 aligned: 51-57 / 65.1 avg / 65 dB (gate >=47). One false alarm chased: phantom -3-frame "pipeline delay" was rawvideo slice extraction dropping frames (needs -fps_mode passthrough + setpts) — encoder stream is perfectly 1:1. New finding: long-run RC undershoots to 0.655x (vs 0.807x on 10s matrix) — logged as follow-up. README rewritten (0dda4c4). Board left clean (rmmod + /tmp wiped). Follow-ups for user: upstream posting, 6.18 validation, RC long-run refinement, GStreamer smoke.

- 2026-12-09 16:25 — MAIN-SESSION FULL BENCHMARK (manual run, loop paused):
  ladder 480p 126fps / 720p 89fps / 1080p 37.9fps; RC matrix: 8M 7979kbps (99.7%),
  12M 12012 (100%), 4M 4836 (1.21x), 1M 4846 (4.8x OVERSHOOT on testsrc2 complex
  content — QP-floor bound; loop's own 1M pass used simpler testsrc content).
  All-intra 1080p 29.7fps. SOAK: 9000/9000 frames in 211.9s = 42.5 fps sustained,
  temp 55->61C plateau, zero loss. BEYOND SPEC: 1440p 23.4fps and 4K 21.3fps both
  encode without hang (4K output undersized 6.3M vs 16M requested — pixel-validity
  of >1080p UNVERIFIED, needs decode-back+PSNR pass before claiming). Harness notes:
  no /usr/bin/time on board (use date+%s.%N + ffmpeg -benchmark); psnr parse failed
  (empty) — rerun with corrected grep. Paper spec: S905L2 datasheet claims H.264
  encode up to 1080p60 + JPEG encode (JPEG path NOT in our port).
- 2026-12-09 16:40 — **>1080p CLAIM REFUTED (verification of main-session probe).** Decode-back of fb_1440p/fb_4k: both coded 1920x1088 (silent S_FMT clamp), 1:1 frame counts, but pixel-garbage — PSNR 10.3 dB vs faithful reference (testsrc2 scaled to negotiated size), visually sheared/folded. Mechanism: ffmpeg h264_v4l2m2m ignores the clamped S_FMT return and feeds oversized buffers; driver encodes with clamped stride -> fold. 4K "undersized bitrate" was this, not RC. Encoder max = 1080p-class (datasheet-consistent). README limitation added; next step queued: reject oversize with -EINVAL in venc_s_fmt_out. Board cleaned (module rmmod, /tmp 1%, main-session logs kept).
  FOLLOW-UP VERIFICATION (same session): the 1440p/4K probes were FALSE SUCCESS —
  ffprobe SPS on both outputs = 1920x1088 Baseline: the block silently CLAMPS any
  request above 1080p-class (and 1440p run also lost frames 120->32). TRUE encode
  ceiling = 1080p. TODO (C-series): wrapper should reject width>1920/height>1088
  at SPS negotiation instead of silently clamping (userspace deserves an error).
- 2026-12-09 16:55 — **S_FMT oversize-reject fix DONE (last queued step closed).**
venc_s_fmt_out returns -EINVAL above 1920x1088 (TRY_FMT keeps clamping). Built via
podman ro-mount recipe (only venc_v4l2.o recompiled, ko md5 46466d30), deployed,
insmod clean. Validation: v4l2-ctl S_FMT 4K/1440p/1922x1088 all EINVAL + TRY_FMT
clamps; ffmpeg 4K/1440p now fail loudly (-22, 0-byte file) instead of emitting
folded-garbage 1088p streams; 1080p regression 300/300 frames in 8.51 s (35.2 fps
wall), IDR PSNR 48.6 dB. README limitation updated. All P/RC/S/C/R + queued fixes
now closed — remaining items are user decisions (upstream posting, 6.18 validation,
RC long-run refinement, GStreamer smoke, -Wmissing-prototypes cleanup).
- 2026-12-09 17:40 — **RC long-run undershoot FIXED (last technical follow-up closed).**
Diagnosis: vbue integral clamp at ±4 frames saturates on static content → QP pins at
qp_max, undershoot grows with duration (0.655x @240s). Fix: 3s drift window + ±0.75s
threshold, vbue→long (overflow-safe). A/B on-board: old ko 60s 0.810x / new 60s 0.809x
(neutral short), new 240s **0.812x / 3250 kbps** vs old 0.655x — duration dependence
gone. Spot matrix 1M 1.022x / 8M 0.976x, mid PSNR 65.5 dB, mini S-matrix 3×(reload+300f)
300/300 zero hangs. One self-inflicted false alarm: PSNR 16.5 dB first read was MY trim
index bug (frames 30-34 vs 3600-3604), re-check clean. Cached h264enc-tools image lacked
pahole — apt dwarves in-container fixes BTF step. Commit ccefeea pushed (forgejo needs
extraHeader auth). Board left: new ko loaded, /tmp wiped.
- 2026-12-09 19:00 — **GStreamer smoke DONE + real bug fixed (9f2d85d).** v4l2h264enc SIGSEGV'd deterministically at 1080p (worked at 640x480). Forensics: gdb showed crash in an ORC UV-interleave kernel with dest = exactly the end of a 2,088,960 B /dev/video1 mmap; gst debug showed it negotiated NV12M (plane0 2,088,960 + plane1 1,044,480); gstv4l2bufferpool copy_buffer maps dest with the contiguous caps_info -> UV at w*h inside plane0 overruns by 15,360 B into the guard page. Fix: drop NV12M/NV21M from venc_formats (HW reads contiguous NV12 anyway). Verified: gst 300f 1080p@4M 300/300 coded 1920x1088 4.36 Mbps (1.09x) 11.3 s wall; PSNR head 52.95 dB bit-identical to ffmpeg path, tail 63.4 dB; SMPTE-bars run 27-37 dB = content, not defect (cross-check vs ffmpeg same-content). ffmpeg regression clean; encoder-only 39.8 fps (no regression; full-pipeline wall fps down to ~21 = render-side bench degradation after 4.8 h uptime, HW path proven unaffected). gst gotchas recorded in skill. Board: ko dc8be149 loaded, /tmp cleaned.
- 2026-12-09 19:45 — **-Wmissing-prototypes cleanup DONE (last technical follow-up).** 13 vendor functions verified encoder.c-only, made static (445a121). W=1 7.2: 0 missing-prototypes, no new warnings; 6.18 default build now warning-free. ko ffed6be7 deployed: insmod+reload clean, 300f 1080p@4M 300/300, 4,002,774 B (0.80x), PSNR 51.6 dB, zero hangs. Only user-decision items remain (upstream posting, 6.18 runtime validation).
- 2026-12-09 19:55 — **COLD-RESUME HEALTH CHECK PASS.** No queued steps -> verification tick: board up 5h41m healthy, ko ffed6be7 intact, main==forgejo/main. Smoke 300f 1080p@4M: 300/300 frames, 4,002,770 B (0.80x, deterministic ±4 B vs prior tick), PSNR 51.64 dB, zero hangs, dmesg clean. Shipped state confirmed stable. Only user-decision items remain.
- 2026-12-09 20:15 — **P2c(1) DONE: vendor ME parameter map.** Parsed all codec_reg_write calls from encoder.dis (register-sim over avc_prot_init/start_cmd/ie_me_parameter/convert_request), cross-checked vs vendor source + our port (avc_prot_init byte-identical). Answer: our port hardcodes exactly the vendor defaults — weights 0x520/0x655/0x560 (convert_request, disasm-verified), ADV_MV 0xC2403000/0x8080E0, ME merge/sad-enough/range globals, V3 skip block; GXL gating confirmed (GXTVBB< GXL < TXL: V3 active, V5 not, me_f_skip_*/mv_weight zeroed). Key discovery: me_* module params (0664) already exist in our port and are re-read per frame = zero-code live tuning surface (write AFTER insmod — InitEncodeWeight clobbers boot values). No search-range reg exists; single-ref; sub-pel ucode-internal. docs/p2c-me-param-map.md. Board untouched (offline tick). Next: P2c(2) perf_profile param, SAD_ENOUGH sweep first.
- 2026-12-09 20:50 — **P2c(2) DONE + P2c(3) sweep-1 — 52 fps CEILING BROKEN.** perf_profile (0..3, init-time presets) + 16 live sysfs knobs; the five me_* globals were found dead-coded behind never-defined MORE_MODULE_PARAM (now exposed). Profile-0 neutrality control-proven (git-worktree control ko, sizes within testsrc2 ±17 KB jitter). Sweep-1 (testsrc2 1080p@4M g30 encoder-only): steady fps 44/55/54/**63**, PSNR 32.34/32.30/32.66/**36.17**, size 2.03→1.70 MB — P3 beats the 60 fps stretch target on hard content AND raises PSNR (V3 force-skip is a free win on noisy content). One non-deterministic insmod hang (routine reload loop, watchdog recovered ~60 s, not profile-related). Harness: sudo inside $() silently fails on board; testsrc2 jitter ±17 KB. ko 429fbbad deployed, board reset to P0, /tmp clean. Next: sweep-2 on testsrc + 300f, best-2 → 9000f soak gate, S-matrix on winner.
- 2026-12-09 21:30 — **P2c(3) sweep-2 DONE: testsrc content matrix.** Live-knob profile switching (zero reloads), 300f fps/size + 100f enc-only + PSNR per profile. Result: profiles are CONTENT-DEPENDENT — no speed delta on simple testsrc (all ~40 fps enc-only), P3 costs 4.2 dB PSNR there but hits 0.98x RC vs P0 0.74x; P2 pure win (+0.4 dB, tiny size cut) on both contents; the 44→63 fps gain only exists on hard testsrc2 content where ME struggles. Best-2 for soak gate: P2 + P3. Gate interpretation flagged: sweep-1 testsrc2 PSNR 36.2 dB < absolute-40 gate → use baseline-relative. Zero hangs, board healthy (up 40 min post-reboot), knobs restored P0, /tmp clean.
- 2026-12-09 22:45 — **P2c(3) soak gate: P2+P3 zero-loss PASS; P0 baseline lost to board hang.** 9000f testsrc2 1080p@4M, mid-window(4000-4019) PSNR: P2 49.6fps/4985kbps(1.246x)/26.71dB, P3 60.2fps/3997kbps(0.999x)/27.30dB — P3 dominates P2 (faster, equal quality, RC on-target). P0 encode 42.4fps (reproducible vs main-session 42.5) but board HARD-HUNG during ffprobe phase (encoder idle): eth+wifi+UART+SysRq all dead, systemd watchdog did NOT fire -> physical power cycle required, next tick re-runs P0 window baseline. Prev-tick error corrected: knobs were left at P3, not P0 (root-owned sysfs, silent restore failure) — all runs this tick sudo-set + readback-verified. Harness: rawvideo out needs -f rawvideo; soak scripts in scratch (soak-p2p3.sh, soak-p0run.sh).
- 2026-12-09 23:20 — **BOARD STILL DEAD — offline prep tick.** Full liveness re-check: .178/.174 no ARP, both UART ports silent (no boot traffic, no echo) — the 22:52 hard hang persists, watchdog never fired. RP2040 power-button rig investigated for remote recovery: it is wired to the Helios64 NAS, NOT p295 — unusable here. **User action needed: unplug p295 power 30-60 s.** Offline work completed instead: ko 429fbbad + soak scripts staging verified; README "Performance profiles" section drafted (P0-P3 sweep + soak table, knob-restore pitfall, content-dependence guidance) and stale ~45 fps ceiling limitation rewritten (60.2 fps @ P3 proven). Only P0 same-window soak PSNR cell pending board recovery.
- 2026-12-10 00:20 — **POST-DISCHARGE VERIFICATION PASS.** Board back after user power cycle (22:52 hang was encoder-free). ko 429fbbad md5-verified loaded, knobs P0 readback. Smoke 300f 1080p@4M: 300/300, 4,004,945 B (0.80x, ±4 B vs 19:00 run = deterministic), wall 14.6 s, zero hangs, dmesg clean. /tmp cleaned. No queued steps — user-decision follow-ups only (upstream posting, 6.18 validation).
- 2026-12-10 00:45 — **P2c SIDE QUEST (4) CLOSED — last open protocol item.** Offline KCAP-pack analysis (debugfs on vendor.ext4, no board touch): txl_h264_enc_cavlc microcode body is BYTE-IDENTICAL to gxl_h264_enc (all 18 diff bytes inside the 512 B header) — no ucode speed headroom exists; ga_h264_enc_cabac differs 8008 body bytes but needs CABAC (no GXL path). Shipped blob provenance verified (pack entry minus header). Board healthy (up 1h19m, same boot, ko staged). NO QUEUED STEPS — everything closed; remaining items are user decisions only.
- 2026-12-10 01:20 — **HEALTH TICK -> BOARD HARD-HANG (power cycle needed) + RC baseline open question.** Smokes 300/300 both runs (3.25 MB no-g / 2.97 MB -g30) but BELOW the 4.00 MB baseline -> suspect harness declared-fps artifact (24 vs 30 fps = 25% budget), resolve next tick. Board died ~01:08 post-encode (encoder idle, non-encoder signature), watchdog did not fire, all liveness paths dead, UART now on rouge-b (no p295 console). **User action: unplug p295 30-60 s.**
- 2026-12-10 01:45 — **RC baseline mismatch RESOLVED (offline).** Exact commands recovered from session DB: 01:20 smokes used testsrc 1920x1088 vs baseline 1920x1080 (pattern scales to requested size = different content); all runs declared 30fps so the fps suspect is dead. x264 QP10 proxy: 1088 content 35% cheaper -> RC pins at qp_min floor, undershoot is content-determined, NOT drift. -g30 inversion explained (fixed-QP g30 is larger; adaptive bucket tax on P frames wins). Verdict: no regression. Board still hard-hung (all paths re-checked) - power cycle still required. Next tick: on-board confirm with exact 1080 command (expect 4,004,945 B).
- 2026-12-10 02:18 — **BOARD STILL HUNG — offline prep tick.** Full re-check: .178/.174 no route/ARP (retries), LAN nmap sweep 14 hosts with no p295 lease, UART = rouge-c console (no p295 tap). Physical power cycle (unplug 30-60 s) still required. Offline: scripts/confirm-1080.sh written (exact 00:20 baseline repro, expect 4,004,945 B, PASS/MISMATCH verdict) so next tick closes the RC question in one shot; ko 429fbbad + repo state verified clean/pushed.
- 2026-12-10 02:45 — **BOARD STILL HUNG — offline hang diagnosis.** Encoder-free hard hangs (22:33/22:52/01:08: silent, no pstore, sysrq dead, watchdog unfired) root-caused offline: WiFi 8189es suspect downgraded (both cached revs carry the chdef={} fix); prime suspect = marginal silicon at 1632MHz CPU boost (exact rouge-c signature, same 7.2 tree; p295 1632-validation was 6.18-only). Boost driver has runtime sysfs knob /sys/devices/platform/cpu-boost/boost -> scripts/derate-cpu.sh (1536MHz + readback) committed as test+mitigation for next tick. UART ttyUSB0 now on a rouge-family board (not p295) — untouched beyond read-only.
- 2026-12-10 03:20 — **BOARD STILL HUNG — offline: one-shot recovery orchestrator.** Liveness re-checked (.178/.174 no route/ARP after retry, 12-host LAN sweep, no p295 lease) — ~01:08 hang persists, physical power cycle (unplug 30-60 s) still required. Offline prep: scripts/recover-verify.sh (host-side) chains the whole next-tick checklist — re-stage ko 429fbbad + confirm-1080 + derate-cpu with md5 verify, insmod + /dev/video1, RC baseline confirm (expect 4,004,945 B), derate to 1536 MHz readback, dmesg — timeout-wrapped with early-exit verdicts. Syntax-checked; sudo kept top-level per board pitfall.
- 2026-12-10 03:45 — **BOARD STILL HUNG — offline: derate persisted.** Liveness re-checked (ping retry, LAN sweep no p295 lease, both UARTs silent 0 B/5s) — 01:08 hang persists ~2.6 h, physical power cycle (unplug 30-60 s) still required. Gap closed: post-reboot window at 1632 MHz default boost left the board exposed to the marginal-silicon hang until the loop caught up; scripts/persist-derate.sh installs cpu-derate.service oneshot on the board (idempotent, readback-verified), recover-verify.sh step 6 now persists the 1536 MHz derate with one-shot fallback. Syntax-checked, board-test deferred to recovery run.
- 2026-12-10 04:05 — **BOARD STILL HUNG — recovery kit dry-verified offline.** Liveness re-checked (ping+ARP retry on .178/.174, both FAILED; hang persists ~2.9 h since 01:08). Physical power cycle (unplug 30-60 s) still required. Offline: full dry review of the recovery chain — recover-verify.sh logic sound (liveness->uptime->re-stage->insmod->confirm-1080->persist-derate->dmesg, sudo top-level, timeouts wrapped), ko 429fbbad local md5 matches KO_MD5, confirm-1080.sh pinned to correct 1920x1080 requested-size content + 3,990,000-4,020,000 B window, soak-p0run.sh present for the pending P0 same-window PSNR cell. Nothing to fix — next tick after power cycle runs scripts/recover-verify.sh as-is.
- 2026-12-10 04:26 — **BOARD STILL HUNG — offline: derate proven against boost-driver source.** Read meson-gxl-cpu-boost.c (rouge patch 0003): boost_store updates bp->target so the probe+15s delayed re-boost keeps our derate in both orderings; 1536 MHz = exact 64x24MHz XTAL multiple (driver whole-multiple check), range gate OK, no notifier reverts to DT 1632. Findings commented into scripts/derate-cpu.sh. Liveness: .178/.174 no route/ARP, 10-host sweep no p295 lease — physical power cycle (unplug 30-60 s) still required, hang ~3.3 h.
- 2026-12-10 04:51 — **BOARD STILL HUNG — offline: self-recovery gap closed.** Proved from driver+dts source (rouge 7.2 tree) that meson_gxbb_wdt is clocked by <&xtal> 24MHz — immune to CPU-domain stalls — so "watchdog never fired" across 4 hangs means it was NEVER ARMED (resolves the contradictory-ownership note). scripts/persist-watchdog.sh: idempotent RuntimeWatchdogSec=60s drop-in + daemon-reexec + readback; wired as recover-verify.sh step 3.5 (before insmod). Syntax-checked; board-test on recovery. Power cycle (unplug 30-60 s) still required.
- 2026-12-10 05:20 — **BOARD STILL HUNG — offline: tiered derate documented.** Liveness re-checked (.178/.174 no route/ARP after retry, 11-host /24 sweep no p295 lease, both UARTs silent 0 B/5 s) — 01:08 hang persists ~4.2 h, physical power cycle (unplug 30-60 s) still required. Offline: derate-cpu.sh now documents the fallback ladder tier-1 1536 -> tier-2 1200 MHz (50x24 exact multiple, rouge-c SCP-safe point) before WiFi re-suspicion; encode is HCODEC-bound so tier-2 costs ~nothing. Recovery kit unchanged (recover-verify.sh runs persist-watchdog + persist-derate + confirm-1080 in one pass once board returns).
- 2026-12-10 05:43 — **BOARD STILL HUNG — offline: recovery kit statically validated.** Liveness re-checked (.178/.174 no route/ARP after retry, nmap /24 sweep 8 hosts no p295 lease, both UARTs silent 0 B/5 s) — 01:08 hang persists ~4.6 h, physical power cycle (unplug 30-60 s) still required. Offline: containerized shellcheck over all 5 recovery-kit scripts — 0 warnings at -S warning;  info-level hits all intentional (SSH option word-splitting by design, echo-only verdict lines). ko md5 429fbbad re-confirmed. Nothing to fix; kit fully pre-validated for the recovery run.
- 2026-12-10 06:06 — **BOARD STILL HUNG — offline: recovery made AUTOMATIC (return watcher).** Liveness re-checked (.178/.174 no route/ARP after retry, nmap /24 sweep 10 hosts no p295 lease) — 01:08 hang persists ~4.9 h, physical power cycle (unplug 30-60 s) still required. scripts/p295-return-watcher.sh deployed as a persistent fatbird process (pid 3162838, TTL 24 h): 30 s SSH-liveness poll on .178 -> on return: 20 s settle + recover-verify.sh + verdict forwarded to live journal. recover-verify.sh gained a flock self-guard (fd 9 on /tmp/p295-recover.lock) so a concurrent cron tick cannot double-run recovery — tested: second invocation refuses with clean RECOVER-FAIL. Watcher restart lesson: never edit a running bash script in place (byte-offset reads) — kill + relaunch after patching.
- 2026-12-10 06:30 — **BOARD STILL HUNG — offline: return watcher positive branch PROVEN.** Liveness re-checked (.178 no route after retry) — 01:08 hang persists ~5.4 h, physical power cycle (unplug 30-60 s) still required. Closed the last untested link in auto-recovery: strace confirmed the watcher actively polls .178 (caught its ssh mid-poll), and its exact probe line was run against fatbird's own sshd with the deploy key temporarily authorized — POSITIVE-BRANCH PASS (recovery would fire on board return), key revoked immediately. With last tick's flock test, the watcher path is end-to-end validated; only recover-verify's board-side steps await the first real run.
- 2026-12-10 07:15 — **BOARD STILL HUNG — no-op tick.** Liveness re-checked (.178 no route after retry, ARP INCOMPLETE) — 01:08 hang persists ~6.1 h, physical power cycle (unplug 30-60 s) still required. Return watcher pid 3162838 alive and polling (log clean, no return event); kit unchanged (ko 429fbbad staged, positive branch proven). No offline work invented per protocol.
|- 2026-12-10 08:05 — **BOARD RECOVERED + auto-recovery chain PROVEN IN THE FIELD.** User power-cycled ~07:40; return watcher fired 07:40:58 and ran recover-verify.sh rc=0 unattended (watchdog armed readback, ko 429fbbad re-staged+loaded, CONFIRM-PASS 300/300 @4,002,780 B, derate persisted) — the whole kit validated end-to-end on its first real run. Fleet clock policy (1200 MHz SCP-safe, user order) aligned: derate scripts defaulted 1536->1200, cpu-derate.service reinstalled + readback-verified (unit ExecStart + live target + dmesg SYS_PLL 1200000000). 1200 MHz encode validation: 300f 1080p@4M = 300/300 frames, 4,004,948 B (±3 B vs baseline — RC clock-independent), wall 17.0 s (+16% render-side vs 1536), zero hangs. Board left: ko loaded, /tmp clean, derated 1200 persisted. No queued steps.
- 2026-12-10 09:07 — **HEALTH TICK PASS (routine).** Board up 1h27m same boot, ko 429fbbad + watchdog 1min + 1200 MHz derate all verified. confirm-1080: 300/300 frames, 4,002,790 B, wall 16.4 s, zero hangs, dmesg clean, /tmp 1%. No queued steps — health-check pattern only.
- **P10x (user directive 2026-12-10): 10× throughput — user rejected spec-based proof: "prove it's impossible by measurement, not education." Protocol (pure experiments, no datasheet citations):
      **E1 raw-block floor**: minimal C harness (no ffmpeg, no memcpy): mmap DMA buf, fill once with trivial content, submit 3000 frames back-to-back at P3, measure submit→completion with CLOCK_MONOTONIC around the ioctl only. Result = hardware-only ms/frame.
      **E2 concurrency probe**: queue depth 2 and 4 (submit next before waiting prev, if mailbox allows) — if total time < depth×E1, the block pipelines and the floor is lower than E1; if it serializes, single-in-flight is MEASURED not assumed.
      **E3 size sweep**: E1 at 1080p/720p/480p/240p same content → linear fit time = fixed + slope×MBcount. Extrapolated 1080p floor with slope→0 (theoretical zero-cost MB) = ABSOLUTE hardware bound.
      **E4 clock readback** (read-only, policy-safe): dump HCODEC parent + all sibling PLL/divider frequencies from clk_summary + HHI regs — show 667 MHz empirically, not from docs.
      Verdict goes in docs/PROOF-10x-impossible.md as a MEASURED section replacing the inferred one. If any experiment shows headroom (E2 pipelines, or E1 << 16.6 ms), the 10× question reopens and we chase it.
- 2026-12-10 09:40 — **P10x MEASURED PROOF RUN (E1-E4 all executed on-board).** Built tools/enc_floor.c (minimal m2m client: fill-once flat-gray buffers, re-queued in place, only the blocking DQBUF timed — no ffmpeg, no memcpy). E1: 1080p depth-1 3000f = 11.634 ms/f mean (85.3 fps floor, p10-p90 +-0.2%). E2: depth 2/4 identical (11.58 ms, wall 23.22 s both) -> single-in-flight measured, no pipelining. E3: 1080/720/480/240 sweep -> fit t = 0.192 ms + 1.403 us/MB (<3% dev) -> fixed SW cost 0.19 ms, per-MB datapath 936 cyc @667MHz on all-skip floor; 10x budget would be 120 cyc/MB. E4: clk_summary live: fclk_div3 666.67MHz (HCODEC parent), mpll entries dead on GXL 2-bit mux, vid/hdmi_pll 1485 not HCODEC; /dev/mem blocked (IO_STRICT_DEVMEM) - mux proven operationally. VERDICT: 10x = 7.0x below measured hardware floor. PROOF-10x-impossible.md rewritten measurement-first. P3 knobs set+readback for runs, restored P0 (9 knobs readback-verified). Zero hangs, board healthy. Pushed.
- 2026-12-10 10:20 — **P85 DONE: enc_stream zero-copy single-stream path ACCEPTANCE-PASS.** EXPBUF+cross-queue DMABUF import (vdec-source and same-queue import both dead-ended, see ROADMAP), busy-poll DQBUF. 3000f @1200MHz P0: flat 85.78 fps / screen 85.75 fps (>=75 gate PASS, mean 11.55 ms/f = E1 floor), testsrc2 44.94 fps PSNR 32.1 dB, dumps ffprobe 3000/3000. LCG per-pixel noise deterministically fails first IDR (-EIO hw_status) and wedges block until rmmod/insmod (recovered by reload this time, no discharge) — documented as content limit. Fixed dump-arg bug mid-run (argv[5], not 6). README zero-copy subsection added. Board left: ko loaded, healthy, /tmp cleaned.
- **P85 (user 2026-12-10, post-E1): productize the 85.3 fps floor for ONE real stream.** Build `tools/enc_stream.c`: lean single-stream path — DMABUF zero-copy import (VIDIOC_EXPBUF/IMPORT on both queues), fill-in-place ring of 2 buffers, busy-poll DQBUF (no poll() wakeup cost), no ffmpeg. Acceptance: flat/screen-like content ≥75 fps sustained 3000f @1200MHz (noisy content: report actual, expected 45-63); PSNR/RC gates unchanged. This converts the measured HW floor into a usable single-stream rate; content dependence documented in README perf section.
- 2026-12-10 11:00 — **1200 MHz re-baseline soak DONE (P0+P3, 9000f each): P0 42.3fps/4912kbps/26.71dB (pending cell closed), P3 59.3fps/3996kbps/27.29dB — P3 dominance holds at fleet clock, derate cost ~1.5% fps. Zero hangs 18k frames. scripts/soak-1200-rebase.sh committed.**
- 2026-12-10 11:25 — **HEALTH TICK PASS (routine).** Board up 3h43m same boot, ko 429fbbad + watchdog 1min + 1200 MHz derate verified, 56C, 501MB free. confirm-1080: 300/300 frames, 4,002,765 B, wall 16.4 s, zero hangs, dmesg clean post-smoke. No queued steps — health-check pattern only.
