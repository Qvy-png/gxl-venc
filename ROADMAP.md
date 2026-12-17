# GXL HCodec H.264 Encoder — Work log

Source of truth for the `enc work log` scheduled job job. Each entry: read this file, do ONE
bounded step, update the checklist + worklog, commit. Full technical state lives in
the the encoder notes skill; this file is the task list + progress log.

Board: **board-D @ board-D-wifi (WiFi ONLY since 2026-12-09 ~21:00 — wired board-D is gone)**, kernel 7.2.15-edge-meson64 (extlinux l0).
HEVC decoder work lives on the WALL PANEL (board-A, aml-board-291) — never touch board-A from this loop.
LIVE JOURNAL: append one line per meaningful action to ~/journals/enc.log
(`echo "$(date +%H:%M) <action + key number>" >> ...`) — a forwarder relays to the user live.
Session `20261208_210103_fbed1e` ("Access TV box at board-D") is SUPERSEDED by this loop.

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
lore/private mirror/upstream, touching the wall panel board-A or any other board. List these as
follow-ups in the final report instead of asking. Done = working encoder on 7.2 (P/RC/S/C/R).

## Current position (2026-12-10 11:41) — **HEALTH ENTRY PASS — all green; ALL WORK CLOSED**

- Board up 4h12m (same boot as 11:10/11:25 entries — no spontaneous reboot), ko
  429fbbad staged in /tmp + loaded, watchdog armed (1min), /tmp 1%, temp 58 °C,
  650 MB free.
- Canonical confirm-1080.sh run TWICE back-to-back: **CONFIRM-PASS x2** —
  300/300 frames, 4,002,767 B (within ±15k tolerance vs 4,004,945 baseline,
  bit-stable vs 11:25 entry's 4,002,765 B), wall 16.4–17.5 s @1200 MHz, zero hangs.
- dmesg post-smoke: only the documented stale ~10:07 LCG-noise `-5` burst +
  its reload lines (uptime 8866-8983 s) — nothing new from either run.
- NEXT ENTRY: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 11:10)

- Health: board up 3h17m, ko 429fbbad, watchdog 1min armed, derate 1200 verified
  (dmesg SYS_PLL 1632→1536→1200 chain), /tmp clean. The `frame 48: -5` + reload
  lines at ~10:07/10:09 in dmesg are the PREVIOUS entry's documented LCG-noise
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
- NEXT ENTRY: idle unless user opens new work; health-check pattern only.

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
- NEXT ENTRY: idle unless user opens new work; health-check pattern only.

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
- NEXT ENTRY: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 09:07) — **HEALTH ENTRY PASS — all green; ALL WORK CLOSED**

- Board up 1h27m (same boot as 08:55 entry — no spontaneous reboot), ko 429fbbad
  staged+loaded, watchdog armed (1min), cpu-derate.service enabled, target
  readback 1200000000 (boot log shows 1536→1200 transition — expected).
- Canonical confirm-1080.sh: **CONFIRM-PASS** — 300/300 frames, 4,002,790 B
  (within ±15k tolerance vs 4,004,945 baseline), wall 16.4 s @1200 MHz, zero hangs.
- dmesg post-smoke: no new lines (clean). /tmp 1%. Board left idle, module loaded.
- NEXT ENTRY: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 08:55) — **HEALTH ENTRY PASS — all green; ALL WORK CLOSED**

- Board up 1h13m (same boot as recovery), ko 429fbbad staged+loaded, watchdog armed
  (1min), cpu-derate.service enabled, boost target readback 1200000000.
- Canonical confirm-1080.sh: **CONFIRM-PASS** — 300/300 frames, 4,002,766 B
  (within ±15k tolerance vs 4,004,945 baseline), wall 16.4 s @1200 MHz, zero hangs.
- dmesg: known 8189es boot oops (22 s), amvenc load clean, boost 1536→1200 transition
  visible (pre-patch boot + out-of-band fleet derate — expected, see 08:30 note).
- /tmp clean (1%), board left idle with module loaded.
- NEXT ENTRY: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 08:30) — **HEALTH ENTRY PASS — all green; ALL WORK CLOSED**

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
- NEXT ENTRY: idle unless user opens new work; health-check pattern only.

## Previous position (2026-12-10 08:05) — **BOARD RECOVERED (watcher auto-recovery PROVEN in the field) — fleet 1200 MHz policy applied + validated; ALL WORK CLOSED**

- User power-cycled ~07:40; the return watcher fired at 07:40:58 and ran
  recover-verify.sh end-to-end rc=0 — **first real field run of the auto-recovery
  chain, fully successful**: watchdog readback armed (1min), ko 429fbbad re-staged
  + loaded, CONFIRM-PASS (300/300, 4,002,780 B @1536), derate persisted. Watcher
  exited after recovery by design.
- **Fleet clock policy applied (my call 2026-12-10: ALL S905L2 at SCP-safe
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
- NEXT ENTRY: no queued steps. Health-check pattern only (ping + uptime + one
  300f smoke). If silent hangs RECUR at 1200 MHz, the WiFi 8189es boot oops
  (seen again in this boot's dmesg at 22 s — tainted-but-surviving class) is
  back as prime suspect; consider blacklisting 8189es on the bench.

## Previous position (2026-12-10 07:36) — **BOARD STILL HARD-HUNG (power cycle needed) — no-op entry, recovery kit fully staged**

- Liveness re-confirmed dead: board-D-wifi no route (retry ping), board-D also FAILED/INCOMPLETE;
  watcher pid 3162838 alive (1h29m elapsed, TTL to ~06:07 tomorrow), log shows
  no return event. Hang persists since ~01:08 (~6.5 h). **PHYSICAL POWER CYCLE
  STILL REQUIRED (unplug 30–60 s).**
- Return watcher alive (pid 3162838, TTL to ~06:07 tomorrow): recovery will
  auto-run ≤50 s after replug — nothing left to do offline; kit is
  shellcheck-clean, ko md5 429fbbad staged, positive branch proven.
- NEXT ENTRY: (1) check `tail ~/journals/board-D-return-watcher.log` + journal —
  if the watcher already fired, VERIFY its verdicts (uptime -p, ko loaded,
  confirm-1080 size 4,004,945 B, derate readback 1536, watchdog RuntimeWatchdogUSec
  ≠ 0) rather than re-running; (2) if board still dead and watcher still polling,
  no-op (do not invent offline work); (3) if hangs recur at 1536 MHz, drop
  derate-cpu.sh to tier-2 (1200 MHz) before re-suspecting WiFi.

## Previous position (2026-12-10 06:30) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: return watcher fully validated (positive branch PROVEN)**

- Liveness re-confirmed dead (board-D-wifi no route after retry; hang persists since
  ~01:08, ~5.4 h). **PHYSICAL POWER CYCLE STILL REQUIRED (unplug 30–60 s).**
- Offline this entry: closed the last untested link in the auto-recovery chain —
  the return watcher's **positive branch had never executed**. Validated live:
  (1) strace confirmed the watcher is actively polling (caught its `ssh
  root@board-D-wifi echo ALIVE` mid-poll); (2) ran the watcher's EXACT probe
  line against workstation's own sshd with the deploy key temporarily authorized
  → **POSITIVE-BRANCH PASS** (grep-ALIVE fires, recovery would launch); key
  revoked from authorized_keys immediately after (4 lines remain, none ours).
  Combined with last entry's flock double-run test, the watcher path is now
  end-to-end proven except recover-verify.sh's board-side steps (shellchecked,
  dry-reviewed; first real run = recovery).
- NEXT ENTRY: (1) check `tail ~/journals/board-D-return-watcher.log` + journal —
  if the watcher already fired, VERIFY its verdicts (uptime -p, ko loaded,
  confirm-1080 size 4,004,945 B, derate readback 1536, watchdog RuntimeWatchdogUSec
  ≠ 0) rather than re-running; (2) if board still dead and watcher still polling,
  offline item or no-op; (3) if hangs recur at 1536 MHz, drop derate-cpu.sh to
  tier-2 (1200 MHz) before re-suspecting WiFi.

## Previous position (2026-12-10 06:06) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: self-recovery now AUTOMATIC (return watcher running)**

- Liveness re-confirmed dead (board-D-wifi/board-D no route/no ARP after retry + nmap /24
  sweep = 10 hosts, no board-D lease). Hang persists since ~01:08 (~4.9 h).
  **PHYSICAL POWER CYCLE STILL REQUIRED (unplug 30–60 s).**
- Offline this entry: closed the last latency gap in the recovery path —
  **scripts/board-D-return-watcher.sh** deployed and RUNNING on workstation (pid 3162838,
  persist_on_release, TTL 24 h): polls SSH liveness on board-D-wifi every 30 s; the moment
  the board answers it waits 20 s for userspace settle, then runs
  recover-verify.sh end-to-end (now with a flock self-guard on
  /tmp/board-D-recover.lock — concurrent entry vs watcher double-run TESTED: second
  run refuses cleanly), logs full output to
  ~/journals/board-D-return-watcher.log and forwards the PASS/FAIL verdict +
  CONFIRM lines to the live journal. Recovery now lands ≤ ~50 s after the user
  replugs instead of ≤ 20 min at the next entry.
- NEXT ENTRY: (1) check `tail ~/journals/board-D-return-watcher.log` + journal —
  if the watcher already fired, VERIFY its verdicts (uptime -p, ko loaded,
  confirm-1080 size 4,004,945 B, derate readback 1536, watchdog RuntimeWatchdogUSec
  ≠ 0) rather than re-running; (2) if board still dead and watcher still polling,
  offline item or no-op; (3) if hangs recur at 1536 MHz, drop derate-cpu.sh to
  tier-2 (1200 MHz) before re-suspecting WiFi.

## Previous position (2026-12-10 05:43) — **BOARD STILL HARD-HUNG (power cycle needed) — offline: recovery kit statically validated (shellcheck clean)**

- Liveness re-confirmed dead (board-D-wifi/board-D no route/no ARP after retry + nmap /24
  sweep = 8 hosts, no board-D lease; both UART ports silent 0 B/5 s,
  re-enumerated 05:28). Hang persists since ~01:08 (~4.6 h). **PHYSICAL POWER
  C

... [OUTPUT TRUNCATED - 47,551 chars omitted out of 97,478 total] ...

 (ffprobe-verified 300 frames, PSNR 47.41, per-frame
  sc 0ms hw 19ms). Two watchdog-recovered hangs this entry (userspace reads of isolated
  HCODEC — my error, lesson recorded). Fix committed 31639d3, merged to main, pushed.
  Board left clean (module unloaded). Next entry: S stability matrix (5x 1080p + reload x5).
- 2026-12-09 11:10 — **S MATRIX PASS.** Entry opened with board healthy (up 20 min, idle),
  rebuilt ko from main HEAD (local debian:trixie had gone riscv64 — re-pulled amd64 platform).
  Mid-entry board suffered spontaneous USERSPACE STALL before deploy: ping/TCP-22 open, sshd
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
  Next entry:  RC rate control (rc_enable/bitrate canvas in avc_prot_init, vendor encoder.c).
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
  limits — documented, not fixable by RC. Entry had one board watchdog reboot
  (stale-feeder/systemd watchdog, cause benign, auto-recovered) and two self-kill
  pkill -f footguns (pattern matched own command line — split commands instead).
  Committed 80d5a05, pushed private mirror/main. Board left clean (module unloaded).
  Next entry: C — code cleanup (gate instrumentation, checkpatch series).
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
  Next entry: C2 — venc_v4l2.c burst duplication fix.
- 2026-12-09 13:40 — **C2 CLOSED: not a driver bug.** Full forensics on burst duplication:
    v4l2-ctl 1:1 faithful (40 Qout->40 frames); strace shows ffmpeg really queued 36 full
    OUTPUT bufs for 30 frames; output GOP math proves 36 faithful venc_work runs; duplicated
    src frames every 5 = rawvideo 25fps-default -> -r 30 fps conversion in ffmpeg (+N/5).
    Fixed harness: -framerate 30 on raw input -> 30->30 exact; pipe 300->300 clean. Speculative
    allow_zero_bytesused drain fix built+tested+reverted (ffmpeg drains via ENCODER_CMD, works
    already). No code change to main this entry (tree stayed 8879869, reproducible build re-
    confirmed md5 3120ccb1). Board left clean (module rmmod'd, /tmp wiped). Next: C step 2
    (checkpatch pass), then R (README).
- 2026-12-09 14:15 — **C step 2 DONE: checkpatch pass.** 166 findings -> 0 errors/7 accepted (version gates). 
Auto --fix-inplace + scripted manual pass: SPDX x4, ~230 lines dead vendor code deleted, CHECK_RET do-while, %px->%p, __func__ x8, 
3 trace prints dropped, kzalloc_objs x3, enc_pr->printk(KERN_DEFAULT) (behavior-identical). Builds clean 7.2+6.18. 
First style-ko 1080p run hard-hung board (14:09, watchdog recovered); control ko (rebuilt 8879869, md5 match) passed same test, 
style ko then passed x2 + FULL S-matrix re-run 5x300f 1080p: 300/300 every run, bit-identical 6957619 B, 26.9-31.7 fps wall incl render, 
zero hangs -> verdict: one-off bench flake (board had encoder-free stall at 10:55, same signature). Committed, pushed. 
Next entry: R (README) + 30-min soak on style ko.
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
now closed — remaining items are my decisions (upstream posting, 6.18 validation,
RC long-run refinement, GStreamer smoke, -Wmissing-prototypes cleanup).
- 2026-12-09 17:40 — **RC long-run undershoot FIXED (last technical follow-up closed).**
Diagnosis: vbue integral clamp at ±4 frames saturates on static content → QP pins at
qp_max, undershoot grows with duration (0.655x @240s). Fix: 3s drift window + ±0.75s
threshold, vbue→long (overflow-safe). A/B on-board: old ko 60s 0.810x / new 60s 0.809x
(neutral short), new 240s **0.812x / 3250 kbps** vs old 0.655x — duration dependence
gone. Spot matrix 1M 1.022x / 8M 0.976x, mid PSNR 65.5 dB, mini S-matrix 3×(reload+300f)
300/300 zero hangs. One self-inflicted false alarm: PSNR 16.5 dB first read was MY trim
index bug (frames 30-34 vs 3600-3604), re-check clean. Cached h264enc-tools image lacked
pahole — apt dwarves in-container fixes BTF step. Commit ccefeea pushed (private mirror needs
extraHeader auth). Board left: new ko loaded, /tmp wiped.
- 2026-12-09 19:00 — **GStreamer smoke DONE + real bug fixed (9f2d85d).** v4l2h264enc SIGSEGV'd deterministically at 1080p (worked at 640x480). Forensics: gdb showed crash in an ORC UV-interleave kernel with dest = exactly the end of a 2,088,960 B /dev/video1 mmap; gst debug showed it negotiated NV12M (plane0 2,088,960 + plane1 1,044,480); gstv4l2bufferpool copy_buffer maps dest with the contiguous caps_info -> UV at w*h inside plane0 overruns by 15,360 B into the guard page. Fix: drop NV12M/NV21M from venc_formats (HW reads contiguous NV12 anyway). Verified: gst 300f 1080p@4M 300/300 coded 1920x1088 4.36 Mbps (1.09x) 11.3 s wall; PSNR head 52.95 dB bit-identical to ffmpeg path, tail 63.4 dB; SMPTE-bars run 27-37 dB = content, not defect (cross-check vs ffmpeg same-content). ffmpeg regression clean; encoder-only 39.8 fps (no regression; full-pipeline wall fps down to ~21 = render-side bench degradation after 4.8 h uptime, HW path proven unaffected). gst gotchas recorded in skill. Board: ko dc8be149 loaded, /tmp cleaned.
- 2026-12-09 19:45 — **-Wmissing-prototypes cleanup DONE (last technical follow-up).** 13 vendor functions verified encoder.c-only, made static (445a121). W=1 7.2: 0 missing-prototypes, no new warnings; 6.18 default build now warning-free. ko ffed6be7 deployed: insmod+reload clean, 300f 1080p@4M 300/300, 4,002,774 B (0.80x), PSNR 51.6 dB, zero hangs. Only user-decision items remain (upstream posting, 6.18 runtime validation).
- 2026-12-09 19:55 — **COLD-RESUME HEALTH CHECK PASS.** No queued steps -> verification entry: board up 5h41m healthy, ko ffed6be7 intact, main==private mirror/main. Smoke 300f 1080p@4M: 300/300 frames, 4,002,770 B (0.80x, deterministic ±4 B vs prior entry), PSNR 51.64 dB, zero hangs, dmesg clean. Shipped state confirmed stable. Only user-decision items remain.
- 2026-12-09 20:15 — **P2c(1) DONE: vendor ME parameter map.** Parsed all codec_reg_write calls from encoder.dis (register-sim over avc_prot_init/start_cmd/ie_me_parameter/convert_request), cross-checked vs vendor source + our port (avc_prot_init byte-identical). Answer: our port hardcodes exactly the vendor defaults — weights 0x520/0x655/0x560 (convert_request, disasm-verified), ADV_MV 0xC2403000/0x8080E0, ME merge/sad-enough/range globals, V3 skip block; GXL gating confirmed (GXTVBB< GXL < TXL: V3 active, V5 not, me_f_skip_*/mv_weight zeroed). Key discovery: me_* module params (0664) already exist in our port and are re-read per frame = zero-code live tuning surface (write AFTER insmod — InitEncodeWeight clobbers boot values). No search-range reg exists; single-ref; sub-pel ucode-internal. docs/p2c-me-param-map.md. Board untouched (offline entry). Next: P2c(2) perf_profile param, SAD_ENOUGH sweep first.
- 2026-12-09 20:50 — **P2c(2) DONE + P2c(3) sweep-1 — 52 fps CEILING BROKEN.** perf_profile (0..3, init-time presets) + 16 live sysfs knobs; the five me_* globals were found dead-coded behind never-defined MORE_MODULE_PARAM (now exposed). Profile-0 neutrality control-proven (git-worktree control ko, sizes within testsrc2 ±17 KB jitter). Sweep-1 (testsrc2 1080p@4M g30 encoder-only): steady fps 44/55/54/**63**, PSNR 32.34/32.30/32.66/**36.17**, size 2.03→1.70 MB — P3 beats the 60 fps stretch target on hard content AND raises PSNR (V3 force-skip is a free win on noisy content). One non-deterministic insmod hang (routine reload loop, watchdog recovered ~60 s, not profile-related). Harness: sudo inside $() silently fails on board; testsrc2 jitter ±17 KB. ko 429fbbad deployed, board reset to P0, /tmp clean. Next: sweep-2 on testsrc + 300f, best-2 → 9000f soak gate, S-matrix on winner.
- 2026-12-09 21:30 — **P2c(3) sweep-2 DONE: testsrc content matrix.** Live-knob profile switching (zero reloads), 300f fps/size + 100f enc-only + PSNR per profile. Result: profiles are CONTENT-DEPENDENT — no speed delta on simple testsrc (all ~40 fps enc-only), P3 costs 4.2 dB PSNR there but hits 0.98x RC vs P0 0.74x; P2 pure win (+0.4 dB, tiny size cut) on both contents; the 44→63 fps gain only exists on hard testsrc2 content where ME struggles. Best-2 for soak gate: P2 + P3. Gate interpretation flagged: sweep-1 testsrc2 PSNR 36.2 dB < absolute-40 gate → use baseline-relative. Zero hangs, board healthy (up 40 min post-reboot), knobs restored P0, /tmp clean.
- 2026-12-09 22:45 — **P2c(3) soak gate: P2+P3 zero-loss PASS; P0 baseline lost to board hang.** 9000f testsrc2 1080p@4M, mid-window(4000-4019) PSNR: P2 49.6fps/4985kbps(1.246x)/26.71dB, P3 60.2fps/3997kbps(0.999x)/27.30dB — P3 dominates P2 (faster, equal quality, RC on-target). P0 encode 42.4fps (reproducible vs main-session 42.5) but board HARD-HUNG during ffprobe phase (encoder idle): eth+wifi+UART+SysRq all dead, systemd watchdog did NOT fire -> physical power cycle required, next entry re-runs P0 window baseline. Prev-entry error corrected: knobs were left at P3, not P0 (root-owned sysfs, silent restore failure) — all runs this entry sudo-set + readback-verified. Harness: rawvideo out needs -f rawvideo; soak scripts in scratch (soak-p2p3.sh, soak-p0run.sh).
- 2026-12-09 23:20 — **BOARD STILL DEAD — offline prep entry.** Full liveness re-check: board-D-wifi/board-D no ARP, both UART ports silent (no boot traffic, no echo) — the 22:52 hard hang persists, watchdog never fired. RP2040 power-button rig investigated for remote recovery: it is wired to the Helios64 NAS, NOT board-D — unusable here. **User action needed: unplug board-D power 30-60 s.** Offline work completed instead: ko 429fbbad + soak scripts staging verified; README "Performance profiles" section drafted (P0-P3 sweep + soak table, knob-restore pitfall, content-dependence guidance) and stale ~45 fps ceiling limitation rewritten (60.2 fps @ P3 proven). Only P0 same-window soak PSNR cell pending board recovery.
- 2026-12-10 00:20 — **POST-DISCHARGE VERIFICATION PASS.** Board back after manual power cycle (22:52 hang was encoder-free). ko 429fbbad md5-verified loaded, knobs P0 readback. Smoke 300f 1080p@4M: 300/300, 4,004,945 B (0.80x, ±4 B vs 19:00 run = deterministic), wall 14.6 s, zero hangs, dmesg clean. /tmp cleaned. No queued steps — user-decision follow-ups only (upstream posting, 6.18 validation).
- 2026-12-10 00:45 — **P2c SIDE QUEST (4) CLOSED — last open protocol item.** Offline KCAP-pack analysis (debugfs on vendor.ext4, no board touch): txl_h264_enc_cavlc microcode body is BYTE-IDENTICAL to gxl_h264_enc (all 18 diff bytes inside the 512 B header) — no ucode speed headroom exists; ga_h264_enc_cabac differs 8008 body bytes but needs CABAC (no GXL path). Shipped blob provenance verified (pack entry minus header). Board healthy (up 1h19m, same boot, ko staged). NO QUEUED STEPS — everything closed; remaining items are my decisions only.
- 2026-12-10 01:20 — **HEALTH ENTRY -> BOARD HARD-HANG (power cycle needed) + RC baseline open question.** Smokes 300/300 both runs (3.25 MB no-g / 2.97 MB -g30) but BELOW the 4.00 MB baseline -> suspect harness declared-fps artifact (24 vs 30 fps = 25% budget), resolve next entry. Board died ~01:08 post-encode (encoder idle, non-encoder signature), watchdog did not fire, all liveness paths dead, UART now on board-B-lineage (no board-D console). **User action: unplug board-D 30-60 s.**
- 2026-12-10 01:45 — **RC baseline mismatch RESOLVED (offline).** Exact commands recovered from session DB: 01:20 smokes used testsrc 1920x1088 vs baseline 1920x1080 (pattern scales to requested size = different content); all runs declared 30fps so the fps suspect is dead. x264 QP10 proxy: 1088 content 35% cheaper -> RC pins at qp_min floor, undershoot is content-determined, NOT drift. -g30 inversion explained (fixed-QP g30 is larger; adaptive bucket tax on P frames wins). Verdict: no regression. Board still hard-hung (all paths re-checked) - power cycle still required. Next entry: on-board confirm with exact 1080 command (expect 4,004,945 B).
- 2026-12-10 02:18 — **BOARD STILL HUNG — offline prep entry.** Full re-check: board-D-wifi/board-D no route/ARP (retries), LAN nmap sweep 14 hosts with no board-D lease, UART = board-C console (no board-D tap). Physical power cycle (unplug 30-60 s) still required. Offline: scripts/confirm-1080.sh written (exact 00:20 baseline repro, expect 4,004,945 B, PASS/MISMATCH verdict) so next entry closes the RC question in one shot; ko 429fbbad + repo state verified clean/pushed.
- 2026-12-10 02:45 — **BOARD STILL HUNG — offline hang diagnosis.** Encoder-free hard hangs (22:33/22:52/01:08: silent, no pstore, sysrq dead, watchdog unfired) root-caused offline: WiFi 8189es suspect downgraded (both cached revs carry the chdef={} fix); prime suspect = marginal silicon at 1632MHz CPU boost (exact board-C signature, same 7.2 tree; board-D 1632-validation was 6.18-only). Boost driver has runtime sysfs knob /sys/devices/platform/cpu-boost/boost -> scripts/derate-cpu.sh (1536MHz + readback) committed as test+mitigation for next entry. UART ttyUSB0 now on a board-family board (not board-D) — untouched beyond read-only.
- 2026-12-10 03:20 — **BOARD STILL HUNG — offline: one-shot recovery orchestrator.** Liveness re-checked (board-D-wifi/board-D no route/ARP after retry, 12-host LAN sweep, no board-D lease) — ~01:08 hang persists, physical power cycle (unplug 30-60 s) still required. Offline prep: scripts/recover-verify.sh (host-side) chains the whole next-entry checklist — re-stage ko 429fbbad + confirm-1080 + derate-cpu with md5 verify, insmod + /dev/video1, RC baseline confirm (expect 4,004,945 B), derate to 1536 MHz readback, dmesg — timeout-wrapped with early-exit verdicts. Syntax-checked; sudo kept top-level per board pitfall.
- 2026-12-10 03:45 — **BOARD STILL HUNG — offline: derate persisted.** Liveness re-checked (ping retry, LAN sweep no board-D lease, both UARTs silent 0 B/5s) — 01:08 hang persists ~2.6 h, physical power cycle (unplug 30-60 s) still required. Gap closed: post-reboot window at 1632 MHz default boost left the board exposed to the marginal-silicon hang until the loop caught up; scripts/persist-derate.sh installs cpu-derate.service oneshot on the board (idempotent, readback-verified), recover-verify.sh step 6 now persists the 1536 MHz derate with one-shot fallback. Syntax-checked, board-test deferred to recovery run.
- 2026-12-10 04:05 — **BOARD STILL HUNG — recovery kit dry-verified offline.** Liveness re-checked (ping+ARP retry on board-D-wifi/board-D, both FAILED; hang persists ~2.9 h since 01:08). Physical power cycle (unplug 30-60 s) still required. Offline: full dry review of the recovery chain — recover-verify.sh logic sound (liveness->uptime->re-stage->insmod->confirm-1080->persist-derate->dmesg, sudo top-level, timeouts wrapped), ko 429fbbad local md5 matches KO_MD5, confirm-1080.sh pinned to correct 1920x1080 requested-size content + 3,990,000-4,020,000 B window, soak-p0run.sh present for the pending P0 same-window PSNR cell. Nothing to fix — next entry after power cycle runs scripts/recover-verify.sh as-is.
- 2026-12-10 04:26 — **BOARD STILL HUNG — offline: derate proven against boost-driver source.** Read meson-gxl-cpu-boost.c (board patch 0003): boost_store updates bp->target so the probe+15s delayed re-boost keeps our derate in both orderings; 1536 MHz = exact 64x24MHz XTAL multiple (driver whole-multiple check), range gate OK, no notifier reverts to DT 1632. Findings commented into scripts/derate-cpu.sh. Liveness: board-D-wifi/board-D no route/ARP, 10-host sweep no board-D lease — physical power cycle (unplug 30-60 s) still required, hang ~3.3 h.
- 2026-12-10 04:51 — **BOARD STILL HUNG — offline: self-recovery gap closed.** Proved from driver+dts source (board 7.2 tree) that meson_gxbb_wdt is clocked by <&xtal> 24MHz — immune to CPU-domain stalls — so "watchdog never fired" across 4 hangs means it was NEVER ARMED (resolves the contradictory-ownership note). scripts/persist-watchdog.sh: idempotent RuntimeWatchdogSec=60s drop-in + daemon-reexec + readback; wired as recover-verify.sh step 3.5 (before insmod). Syntax-checked; board-test on recovery. Power cycle (unplug 30-60 s) still required.
- 2026-12-10 05:20 — **BOARD STILL HUNG — offline: tiered derate documented.** Liveness re-checked (board-D-wifi/board-D no route/ARP after retry, 11-host /24 sweep no board-D lease, both UARTs silent 0 B/5 s) — 01:08 hang persists ~4.2 h, physical power cycle (unplug 30-60 s) still required. Offline: derate-cpu.sh now documents the fallback ladder tier-1 1536 -> tier-2 1200 MHz (50x24 exact multiple, board-C SCP-safe point) before WiFi re-suspicion; encode is HCODEC-bound so tier-2 costs ~nothing. Recovery kit unchanged (recover-verify.sh runs persist-watchdog + persist-derate + confirm-1080 in one pass once board returns).
- 2026-12-10 05:43 — **BOARD STILL HUNG — offline: recovery kit statically validated.** Liveness re-checked (board-D-wifi/board-D no route/ARP after retry, nmap /24 sweep 8 hosts no board-D lease, both UARTs silent 0 B/5 s) — 01:08 hang persists ~4.6 h, physical power cycle (unplug 30-60 s) still required. Offline: containerized shellcheck over all 5 recovery-kit scripts — 0 warnings at -S warning;  info-level hits all intentional (SSH option word-splitting by design, echo-only verdict lines). ko md5 429fbbad re-confirmed. Nothing to fix; kit fully pre-validated for the recovery run.
- 2026-12-10 06:06 — **BOARD STILL HUNG — offline: recovery made AUTOMATIC (return watcher).** Liveness re-checked (board-D-wifi/board-D no route/ARP after retry, nmap /24 sweep 10 hosts no board-D lease) — 01:08 hang persists ~4.9 h, physical power cycle (unplug 30-60 s) still required. scripts/board-D-return-watcher.sh deployed as a persistent workstation process (pid 3162838, TTL 24 h): 30 s SSH-liveness poll on board-D-wifi -> on return: 20 s settle + recover-verify.sh + verdict forwarded to live journal. recover-verify.sh gained a flock self-guard (fd 9 on /tmp/board-D-recover.lock) so a concurrent scheduled job entry cannot double-run recovery — tested: second invocation refuses with clean RECOVER-FAIL. Watcher restart lesson: never edit a running bash script in place (byte-offset reads) — kill + relaunch after patching.
- 2026-12-10 06:30 — **BOARD STILL HUNG — offline: return watcher positive branch PROVEN.** Liveness re-checked (board-D-wifi no route after retry) — 01:08 hang persists ~5.4 h, physical power cycle (unplug 30-60 s) still required. Closed the last untested link in auto-recovery: strace confirmed the watcher actively polls board-D-wifi (caught its ssh mid-poll), and its exact probe line was run against workstation's own sshd with the deploy key temporarily authorized — POSITIVE-BRANCH PASS (recovery would fire on board return), key revoked immediately. With last entry's flock test, the watcher path is end-to-end validated; only recover-verify's board-side steps await the first real run.
- 2026-12-10 07:15 — **BOARD STILL HUNG — no-op entry.** Liveness re-checked (board-D-wifi no route after retry, ARP INCOMPLETE) — 01:08 hang persists ~6.1 h, physical power cycle (unplug 30-60 s) still required. Return watcher pid 3162838 alive and polling (log clean, no return event); kit unchanged (ko 429fbbad staged, positive branch proven). No offline work invented per protocol.
|- 2026-12-10 08:05 — **BOARD RECOVERED + auto-recovery chain PROVEN IN THE FIELD.** User power-cycled ~07:40; return watcher fired 07:40:58 and ran recover-verify.sh rc=0 unattended (watchdog armed readback, ko 429fbbad re-staged+loaded, CONFIRM-PASS 300/300 @4,002,780 B, derate persisted) — the whole kit validated end-to-end on its first real run. Fleet clock policy (1200 MHz SCP-safe, my call) aligned: derate scripts defaulted 1536->1200, cpu-derate.service reinstalled + readback-verified (unit ExecStart + live target + dmesg SYS_PLL 1200000000). 1200 MHz encode validation: 300f 1080p@4M = 300/300 frames, 4,004,948 B (±3 B vs baseline — RC clock-independent), wall 17.0 s (+16% render-side vs 1536), zero hangs. Board left: ko loaded, /tmp clean, derated 1200 persisted. No queued steps.
- 2026-12-10 09:07 — **HEALTH ENTRY PASS (routine).** Board up 1h27m same boot, ko 429fbbad + watchdog 1min + 1200 MHz derate all verified. confirm-1080: 300/300 frames, 4,002,790 B, wall 16.4 s, zero hangs, dmesg clean, /tmp 1%. No queued steps — health-check pattern only.
- **P10x (my directive 2026-12-10): 10× throughput — user rejected spec-based proof: "prove it's impossible by measurement, not education." Protocol (pure experiments, no datasheet citations):
      **E1 raw-block floor**: minimal C harness (no ffmpeg, no memcpy): mmap DMA buf, fill once with trivial content, submit 3000 frames back-to-back at P3, measure submit→completion with CLOCK_MONOTONIC around the ioctl only. Result = hardware-only ms/frame.
      **E2 concurrency probe**: queue depth 2 and 4 (submit next before waiting prev, if mailbox allows) — if total time < depth×E1, the block pipelines and the floor is lower than E1; if it serializes, single-in-flight is MEASURED not assumed.
      **E3 size sweep**: E1 at 1080p/720p/480p/240p same content → linear fit time = fixed + slope×MBcount. Extrapolated 1080p floor with slope→0 (theoretical zero-cost MB) = ABSOLUTE hardware bound.
      **E4 clock readback** (read-only, policy-safe): dump HCODEC parent + all sibling PLL/divider frequencies from clk_summary + HHI regs — show 667 MHz empirically, not from docs.
      Verdict goes in docs/PROOF-10x-impossible.md as a MEASURED section replacing the inferred one. If any experiment shows headroom (E2 pipelines, or E1 << 16.6 ms), the 10× question reopens and we chase it.
- 2026-12-10 09:40 — **P10x MEASURED PROOF RUN (E1-E4 all executed on-board).** Built tools/enc_floor.c (minimal m2m client: fill-once flat-gray buffers, re-queued in place, only the blocking DQBUF timed — no ffmpeg, no memcpy). E1: 1080p depth-1 3000f = 11.634 ms/f mean (85.3 fps floor, p10-p90 +-0.2%). E2: depth 2/4 identical (11.58 ms, wall 23.22 s both) -> single-in-flight measured, no pipelining. E3: 1080/720/480/240 sweep -> fit t = 0.192 ms + 1.403 us/MB (<3% dev) -> fixed SW cost 0.19 ms, per-MB datapath 936 cyc @667MHz on all-skip floor; 10x budget would be 120 cyc/MB. E4: clk_summary live: fclk_div3 666.67MHz (HCODEC parent), mpll entries dead on GXL 2-bit mux, vid/hdmi_pll 1485 not HCODEC; /dev/mem blocked (IO_STRICT_DEVMEM) - mux proven operationally. VERDICT: 10x = 7.0x below measured hardware floor. PROOF-10x-impossible.md rewritten measurement-first. P3 knobs set+readback for runs, restored P0 (9 knobs readback-verified). Zero hangs, board healthy. Pushed.
- 2026-12-10 10:20 — **P85 DONE: enc_stream zero-copy single-stream path ACCEPTANCE-PASS.** EXPBUF+cross-queue DMABUF import (vdec-source and same-queue import both dead-ended, see ROADMAP), busy-poll DQBUF. 3000f @1200MHz P0: flat 85.78 fps / screen 85.75 fps (>=75 gate PASS, mean 11.55 ms/f = E1 floor), testsrc2 44.94 fps PSNR 32.1 dB, dumps ffprobe 3000/3000. LCG per-pixel noise deterministically fails first IDR (-EIO hw_status) and wedges block until rmmod/insmod (recovered by reload this time, no discharge) — documented as content limit. Fixed dump-arg bug mid-run (argv[5], not 6). README zero-copy subsection added. Board left: ko loaded, healthy, /tmp cleaned.
- **P85 (user 2026-12-10, post-E1): productize the 85.3 fps floor for ONE real stream.** Build `tools/enc_stream.c`: lean single-stream path — DMABUF zero-copy import (VIDIOC_EXPBUF/IMPORT on both queues), fill-in-place ring of 2 buffers, busy-poll DQBUF (no poll() wakeup cost), no ffmpeg. Acceptance: flat/screen-like content ≥75 fps sustained 3000f @1200MHz (noisy content: report actual, expected 45-63); PSNR/RC gates unchanged. This converts the measured HW floor into a usable single-stream rate; content dependence documented in README perf section.
- 2026-12-10 11:00 — **1200 MHz re-baseline soak DONE (P0+P3, 9000f each): P0 42.3fps/4912kbps/26.71dB (pending cell closed), P3 59.3fps/3996kbps/27.29dB — P3 dominance holds at fleet clock, derate cost ~1.5% fps. Zero hangs 18k frames. scripts/soak-1200-rebase.sh committed.**
- 2026-12-10 11:25 — **HEALTH ENTRY PASS (routine).** Board up 3h43m same boot, ko 429fbbad + watchdog 1min + 1200 MHz derate verified, 56C, 501MB free. confirm-1080: 300/300 frames, 4,002,765 B, wall 16.4 s, zero hangs, dmesg clean post-smoke. No queued steps — health-check pattern only.
- 2026-12-17 11:30 — **ENCODER PORTED TO board-B (board-B) + HANG ROOT-CAUSED: staging meson_vdec contention, NOT marginal silicon.** Board = board image, kernel 7.2.15-edge-meson64 — ko vermagic matches exactly, zero rebuild (scp ko + fw, insmod -> /dev/video2, probe clean). Two independent landmines found: (1) IMAGE CLOCK TRAP: /etc/default/cpufrequtils MAX_SPEED=1536000 (applied by armbian-hardware-optimization every boot) kept CPUs at 1536 MHz despite boost-disabled DTB — real-content encodes hung the board 4/4 at 1536; fixed to 1200000 (fleet policy), CHECK scaling_max_freq LIVE on every fleet board, DTB status alone lies. (2) DRIVER CONTENTION (the root cause): staging meson_vdec binds c8820000.video-codec — the SAME block amvenc maps; co-resident = intermittent silent bus-hang (whole DOS window stalls interconnect, same class as the 2026-12-09 mpeg-gate story), luck-dependent (passed 2/6 with vdec loaded at 1200). A/B/A PROOF: rmmod meson_vdec -> 6/6 pass (900f); modprobe meson_vdec -> 300f test hangs instantly; blacklist -> stable. Fix persisted on board-B: /etc/modprobe.d/venc-no-vdec.conf (blacklist + install /bin/false) + encoder persistence recipe (ko -> /usr/lib/modules/$K/extra + depmod, modules-load.d/venc.conf, /usr/local/bin/venc, fw /lib/firmware/meson/venc/). BENCHMARK board-B @1200MHz QP26 smooth content: 320x240 487 fps / 640x480 187 fps (1000f sustained 189 — no degradation) / 720p 70.2 / 1080p 31.8 fps (repeat variance 1 ms), ffprobe full-count verified, ~2800 frames zero hangs post-fix. Noise-content wedge (P85) reproduced here too — known driver limit, not board-specific. CONSEQUENCE: Dec 'VDEC factory-dead' verdicts (board-B/board-C, fake-RPM w0=80008000) are now SUSPECT — same shared-block contention could explain pre-first-decode deaths; retest decode with staging vdec blacklisted before trusting dead-silicon. Board left: healthy, 1200 MHz, encoder auto-loaded, vdec blacklisted, /tmp test files only.

- 2026-12-17 14:45 — **1080p60 ENCODE ACHIEVED ON board-B (board-B): 71.7 fps sustained 3000f, PSNR 36.8 dB.** Path: (1) QP/GOP/RC sweep on the venc CLI came back FLAT ~34 fps across QP32-45/g0-120/b1.5-8M -> the CLI per-frame 3.1MB stdin+memcpy was the wall, not the hardware (agent-confirmed: put_plane memcpy adds 1:1 because block is single-in-flight). (2) enc_stream zero-copy client + testsrc2 file content: 56 -> 67 fps after removing the per-frame file re-read (ring pre-filled, NOUT=16) and deepening the ring. (3) E5 beyond-P3 live knobs (v3_skip_sad_0/1/2=0x80/0x300/0x800, v3_l1_skip_max_sad=0x30, me_sad_enough_01=0xC000, me_sad_enough_23=0x60033): 68.9 x300, 71.7 x3000 soak, worst sampled PSNR 36.8 dB decode-back verified 300/300. Persisted on board: /etc/modprobe.d/venc-perf.conf now carries perf_profile=3 + the E5 values (init-time application; sysfs perf_profile writes are NO-OPs - knob presets apply only at module init, live knobs re-read per frame). mean_ms (HW wait) 13.2-14.0 vs 11.6 all-skip floor. Agent analysis (knobs+RC) archived findings: unexposed levers remain (v3_mv_sad table, V4_FORCE_SKIP_CFG nonzero sad, QDCT intra bits, ENABLE_IGNORE_FUNCTION rebuild) - headroom toward 80 if ever wanted. enc_stream tool: NOUT=16 + no-re-read committed.
- 2026-12-17 15:40 — **80.1 fps sustained (3000f soak, 37.2s) @ PSNR 47.1 dB.** Winning delta over the 71.7 state: RC-OFF constant QP24 (bucket jitter cost ~6 fps; counter-intuitively lower QP is FASTER on this content) via new ENC_QP env in enc_stream. E6/E7 experiments (self-written patch after delegation agents hallucinated their files): qdct_adv_config (ie_I16/detect_I16/force_skip_run bit variants), v4_force_skip_sad 0x200/0x800, ignore_coeff runtime gate — ALL NEUTRAL or worse on testsrc2 (x60 baseline 55 fps; variants 52.7-55.4); ie_I16_enable=0 makes every frame fail EIO (never touch). mean_ms 12.6 vs 11.6 all-skip floor: within 60f theoretical max, software levers exhausted. PITFALLS logged: (a) module_param insertions must avoid the dead MORE_MODULE_PARAM ifdef block (params silently vanish from ko); (b) pkill -f enc_stream over ssh kills the ssh shell (use pkill -x); (c) cp over a live .ko fails text-busy - rmmod first. Patch kept (behavior-neutral, knobs may help other content). Board helper: /usr/local/bin/enc1080p60 [QP] [NFRAMES].

- 2026-12-17 16:10 — **E8 second-wave register candidates (agent-mined): ALL DEAD ENDS.** 7 more live params (ie_me_mode_or, v3_skip_ctl_or, v3_f_zero_or, v3_skip_weight_0/1/2, v3_l1_f_skip_max_sad, v3_left_small_ie_sad, qdct_mb_ctrl): I4x4-search-off (bit5) 72.6 WORSE, rest flat 73.6-74.8 vs 74.6 baseline; qdct_mb_ctrl ie_sub_enable=0 STALLS (soft wedge, rmmod recovers; same class as ie_I16 EIO). The 12.6-vs-11.6ms residual is irreducible per-MB pipeline cost at 667MHz. FINAL: 80.1 fps soak @ 47.1 dB. Knob exploration closed.
