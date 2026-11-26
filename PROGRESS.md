# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-25
Last updated: 2026-11-26 (cycle 20)

## In progress

- No workflow is running. `shard-0` holds no unmerged unit. The 20 target-app clones (1.9 GB,
  gitignored) exist only under `shard-0/apps/`.
- M2: the patched compiler is built. `toolchain/patches/swift/` holds three patches (the triple
  `<arch>-nashi-linux-gnu`: platform name `nashi`, `os(iOS)` true, ObjC interop on by default);
  `toolchain/build` applies them to a copy `$NASHI_TOOLCHAIN_DIR/swift-nashi` and builds from it
  (`~/.cache/nashi-toolchain`, record `build/nashi-built.json`). No standard library for the
  target yet. `uuid-dev` is installed on the host since 2026-11-26: a start of `toolchain/build`
  needs no `CMAKE_INCLUDE_PATH` or `CMAKE_LIBRARY_PATH`.
- A job of `toolchain/build` now keeps a copy of the last good compiler (`build/nashi-kept/<n>`)
  and the record names it, so `make check` no longer fails while a job runs or after a failed
  one. No job has yet run on the real tree since that change: the first one makes the first
  copy (about 0.5 GiB), and ends without building if it cannot. Open edges are in
  `docs/known-gaps.md` (Harness); the one that matters in practice: do not start two jobs
  during one `make check`.
- M3 beside M2: `Combine/Protocols` (356 public probes) and `Combine/Sink` (255) are merged and
  on the ratchet list (6,847 lines); the last trial area is `Combine/Subjects`.

## Next three things

1. `M2/judges-by-change` (`task-loop`, critical, first in the queue; instruction of the human on
   2026-11-26 about slow progress): `make check` and the merge queue rerun only what a unit's
   paths can affect, with the cycle's one full run on main kept. Already in force
   (`harness/CYCLE.md` step 7): a `make check` the merge queue ran on the merged tree is not
   repeated on main for the same commit. Run this item alone: it changes the judges.
2. `Combine/Subjects` (`area-loop`, milestone `M3`, ordinary gate, `baseline: false`), the last
   of the three trial areas (section 4.6). In cycle 20 `Combine/Sink` merged in one run of
   2 h 24 min; a run that returns `waiting-for-oracle` leaves its job in `oracle/queue/`: wait
   until the daemon has emptied the queue, then launch a fresh run (a resume replays the cached
   answer). After it, read the three areas' findings and amend `RULEBOOK.md` and the prompts
   before the rollout; the recurring kind is behavior chosen by the implementation where no
   probe observes it (mirrors, playground descriptions, traps after a discarded probe).
3. Then `M2/target-availability`, `M2/objc4-elf`, `M2/blocks-runtime` (toolchain items share
   `toolchain/patches/**`, `toolchain/tests/**`, `ThirdParty/**`: narrow the paths or run one
   at a time). Rework takes one slot in three: `M1/implementer-commit-mark`,
   `M1/r2-exists-status`, `M1/judge-hardening`. Two units of one shard must not run at once
   when each runs `make check` there. Reword license markers quoted in findings before
   appending them to the log. `rule-amend` has not run since
   before cycle 16; only catch-all kinds are over five (PROMPT_AMENDMENTS item 22(c)). A run
   cut off by a usage limit is `lost`: resume it with `resumeFromRunId` after the reset. When
   `tools/state-budget` names a file that the criteria of step 10 cannot bring under budget,
   ADR-0025 says what else may go.

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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


- 2026-11-25 (cycle 16): **M1 complete** (ADR-0023). One `task-loop` run on
  `M1/quarantine-discard` (7 findings, 1 must-fix, fixed; the first attempt came back lost when
  the fixer hit an API 529 and the same run was resumed from the cached review): merged, and
  `tools/conform --discard` removed the one quarantined probe (`622888c`). `make check` passed
  on main before the cycle and after the discard, printing verification (a), (b) and (c) as
  holding: 6,639 public and 1,638 holdout probes, 7,771 listed by the ratchet. M2 decomposed
  under `## M2` with three trial lines; the three open M1 rework lines moved there.
