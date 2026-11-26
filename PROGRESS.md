# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-26
Last updated: 2026-11-26 (cycle 21)

## In progress

- No workflow is running. `shard-0` holds no unmerged unit. The 20 target-app clones (1.9 GB,
  gitignored) exist only under `shard-0/apps/`.
- M2: the patched compiler is built. `toolchain/patches/swift/` holds three patches (the triple
  `<arch>-nashi-linux-gnu`: platform name `nashi`, `os(iOS)` true, ObjC interop on by default);
  `toolchain/build` applies them to a copy `$NASHI_TOOLCHAIN_DIR/swift-nashi` and builds from it
  (`~/.cache/nashi-toolchain`, record `build/nashi-built.json`). No standard library for the
  target yet. No job of `toolchain/build` has run on the real tree since it keeps a copy of the
  last good compiler: the first one makes the first copy (about 0.5 GiB). Do not start two jobs
  during one `make check`.
- The judges run by change since cycle 21 (`tools/check-scope`): `make check` in a shard and the
  merge queue run what the unit's paths can reach (documents 14 s, harness about 2 min,
  toolchain 2.5 min, a Combine area about 6.5 min, measured), and `make check` on main is always
  the full run (30 min). `Combine/Subjects` was the first unit merged through the narrowed
  gate (scope `lint swift conform=Combine`); no full run has been made on main since that
  merge (`399f7660`): step 4 of cycle 22 is it. If it fails there, the cause is that unit or the
  narrowing: repair by `burndown` and queue the hole in `tools/check-scope` as a critical task.
- M3 beside M2: the three trial areas are merged (`Combine/Protocols`, `Combine/Sink`,
  `Combine/Subjects`; 7,074 lines on the ratchet list). The trial findings were read and
  `RULEBOOK.md` has R62 (an unobserved choice assumes the least and is named under "Not probed")
  and R63 (the implementer brings the memo up to date with the oracle run). The rollout is
  queued: fifteen `Combine/*` areas under `## M2` in `BACKLOG.md`, with the toolchain items
  placed between them.

## Next three things

1. Cycle 22 takes what `tools/next-work` prints: `M3/subjects-memo` (`task-loop`, ordinary, a
   document only), `Combine/Published` (`area-loop`, ordinary gate), `M2/target-availability`
   (`task-loop`, critical). The memo task and the toolchain task touch disjoint paths and their
   checks are now minutes, so they can share one `task-loop` run; the area runs by itself
   after it (two units of one shard must not run `make check` there at once).
2. Then `Combine/Sequence`, `Combine/Mapping`, `M2/objc4-elf`, `M2/blocks-runtime` in the order
   of the backlog (toolchain items share `toolchain/patches/**`, `toolchain/tests/**`,
   `ThirdParty/**`: one at a time). An `area-loop` run that returns `waiting-for-oracle` leaves
   its job in `oracle/queue/`: wait until the daemon has emptied the queue, then launch a fresh
   run (a resume replays the cached answer). A run cut off by a usage limit is `lost`: resume
   it with `resumeFromRunId` after the reset.
3. Rework takes one slot in three: `M1/implementer-commit-mark`, `M1/r2-exists-status`,
   `M1/judge-hardening`. Reword license markers quoted in findings before appending them to the
   log. `rule-amend` has not run since before cycle 16; only catch-all kinds are over five
   (PROMPT_AMENDMENTS item 22(c)). When `tools/state-budget` names a file that the criteria of
   step 10 cannot bring under budget, ADR-0025 says what else may go. The Combine fuzzer
   (section 7.7) and the Foundation integration of Combine (schedulers of Foundation,
   `NotificationCenter`, `Timer`, `URLSession` publishers; after M4 gives Foundation a target)
   are not queued yet.

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
- 2026-11-26 (cycle 21, about 5 hours, no stop at a usage limit): two workflow runs, two units
  merged with one reviewer each (16 findings, 2 must-fix, both fixed). `M2/judges-by-change`
  (`task-loop`, critical; 9, 2): `tools/check-scope` decides from a unit's paths what
  `make check` and the merge queue run; the two must-fix findings (probes of another module
  that import a changed one, the verification of the judges skipped in a narrowed run) were
  fixed by running and verifying every probe in the narrowed ratchet; judged by the full run.
  `Combine/Subjects` (`area-loop`; 7, 0): `Subject`, `PassthroughSubject`,
  `CurrentValueSubject`, `AnyPublisher`; 227 public and 57 holdout probes, 284 goldens, all
  public probes pass through the ordinary gate, in 1 h 48 min. `make check` passed on main
  before the cycle (30 min). Supervisor: R62 and R63 added from the trial findings, the M3
  rollout queued, open findings listed in `docs/known-gaps.md`.

- 2026-11-26 (cycle 20, about 6.5 hours, no stop at a usage limit): three workflow runs, three
  units merged with one reviewer each (23 findings, 1 must-fix, fixed).
  `M2/check-during-build` (`task-loop`; 10, 1): a job keeps the last good compiler and its
  record usable until the new build has ended with status 0. `M2/acceptance-in-check`
  (`task-loop`; 6, 0): `make check` runs the acceptance runner's tests, and test 5 is really
  built with the official toolchain. `Combine/Sink` (`area-loop`; 7, 0): `Subscribers.Sink`,
  `Subscribers.Assign`, `AnyCancellable`, `Just`, `Empty`, `Fail`; 255 public probes pass
  through the ordinary gate; one probe that ended the oracle process was discarded.
  `make check` passed on main before the cycle and in the merge queue for each unit. On the
  overseeing session's notes: uuid-dev wording corrected, three state files pruned (ADR-0025),
  `M2/judges-by-change` queued and `harness/CYCLE.md` step 7 amended.

- 2026-11-25 (cycle 19, about 9.5 hours, of which about 3 stopped at the Fable usage limit):
  four workflow runs for two units, both merged (18 findings, 3
  must-fix, all fixed). `M2/toolchain-target` (`task-loop`; 9, 2): the Nashi target as three
  patches to `swift` and the patched compiler built; the first run was lost when the fixer hit
  the usage limit, and the resumed run merged. `Combine/Protocols` (`area-loop`; 9, 1): 460
  probes written, 448 goldens, 11 probes that crashed the simulator and 1 quarantined probe
  settled by the author; 356 public probes pass against `Sources/Combine` through the ordinary
  gate; the first run came back `waiting-for-oracle` and a fresh run merged. `make check`
  passed on main before the cycle and after each merge. Queued: `M2/check-during-build`,
  `M2/target-availability`.

- 2026-11-25 (cycle 18, about 5 hours): three `task-loop` runs, three units merged with one
  reviewer each (21 findings, 6 must-fix, all fixed): `M2/toolchain-build-stock` (8, 2;
  `toolchain/build`, and the real build: swiftc and the standard library of Swift 6.4.3 from the
  pinned checkout in 1 h 22 min, 7.4 GiB, hello-world runs), `M2/objc4-license-files` (10, 4;
  per-file license list for objc4), `M3/combine-target` (3, 0; an empty `Combine` target that
  probes can import; its first run came back lost, uncommitted, because the other run's
  uncommitted file failed `make check` in the shared shard; the second run committed and
  merged). `make check` passed on main before the cycle and after all merges, once the
  supervisor had reworded a quoted license marker in a log line it appended. Queued: the
  Combine trial areas (`Combine/Protocols`, `Combine/Sink`, `Combine/Subjects`).

- 2026-11-25 (cycle 17, about 4 hours): the M2 trial run. One `task-loop` run, three units merged
  with one reviewer each (25 findings, 7 must-fix, all fixed): `M2/toolchain-pins` (7, 1; 44
  repositories of the Swift 6.4.3 release pinned, `toolchain/fetch` with `--check`),
  `M2/objc4-vendor` (9, 2; objc4-951.7 unmodified, APSL isolation in `tools/license-check`),
  `M2/acceptance-tests` (9, 4; sources of tests 1-5 and `toolchain/acceptance/run`). `make check`
  passed on main before the cycle and in the merge queue for each unit; after the merges it
  failed once on the supervisor's own log lines (quoted license markers, reworded) and then passed. Queued:
  `M2/acceptance-in-check`, `M2/objc4-license-files` (ADR-0024: the LLVM headers inside objc4).
  State files pruned (PROMPT_AMENDMENTS item 25).
