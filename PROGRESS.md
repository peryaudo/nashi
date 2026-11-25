# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-25
Last updated: 2026-11-25 (cycle 17)

## In progress

- No workflow is running. `shard-0` holds no unmerged unit. The 20 target-app clones (1.9 GB,
  gitignored) exist only under `shard-0/apps/`.
- M2: the trial run is done (ADR-0024). On main: `toolchain/PINS.json` and `toolchain/fetch`,
  unmodified objc4-951.7 in `ThirdParty/objc4/`, acceptance tests 1-5 and their runner in
  `toolchain/acceptance/`. Nothing is fetched or built yet: `$NASHI_TOOLCHAIN_DIR` is empty.

## Next three things

1. `M2/toolchain-build-stock`, alone in its run (`task-loop`): it is the long pole (hours on 6
   cores and 15 GB; fetch and build run in the background in `$NASHI_TOOLCHAIN_DIR`, outside the
   worktrees). `M2/objc4-license-files` can run beside it; `M2/acceptance-in-check` shares
   `Makefile` with it, so it goes in a run of its own.
2. While the compiler builds, §9.1 allows M3 Combine in parallel: decompose a few Combine areas
   (pure Swift, a `Combine` target in `Package.swift`, ordinary gate, not baseline) and trial
   `area-loop` on three of them. `tools/next-work` reads only the current milestone's section,
   so such lines go under `## M2` with a note that they are M3 work.
3. Refine the M2 lines after `toolchain-build-stock` with what the build shows: their
   `toolchain/tests/**` and `toolchain/patches/**` paths overlap, so launch them one at a time
   or narrow the paths, and give every line that adds a test file `Makefile` in its `paths=`.
   Rework takes one slot in three: `M1/implementer-commit-mark`, `M1/r2-exists-status`,
   `M1/judge-hardening`. `make check` takes about 20 minutes; run it in the background, and
   reword license markers quoted in findings before appending them to the log
   (`docs/known-gaps.md`, Harness).

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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

- 2026-11-25 (cycle 15, about 10.5 hours): three workflow runs, five units merged; `make check`
  passed on main before the cycle, after the two tasks (19 minutes), and after the last merge
  (58 minutes). `task-loop`: `M1/runner-exclusion-reuse` (7 findings, 3 must-fix; exclusions are
  kept per probe, a filtered run still builds the whole tree, ADR-0022) and
  `M1/area-loop-long-commands` (12, 3; helpers start long judges in the background). `area-loop`
  on `Foundation/DateFormatter`, `ISO8601DateFormatter`, `PropertyListEncoder`: the first run
  came back lost for all three (Claude Code refused the long-judge start command; fixed on main
  by the overseeing session, `7ef4ee3`; nothing recorded), the second merged all three through
  the baseline gate (43 findings, 10 must-fix). 106 more public probes fail on Linux
  (DateFormatter 98, ISO8601DateFormatter 8): in `docs/known-gaps.md`, queued under `## M4`.
  M1 is not recorded as complete: verification (a) does not hold while one probe is quarantined
  (ADR-0022); queued `M1/quarantine-discard`.

- 2026-11-24 (cycle 14, about 8 hours): two workflow runs, five units merged; `make check` passed
  on main before the cycle, after `M1/check-probe-runs`, after `Foundation/NumberFormatter`, and
  after the last merge (56 minutes). `task-loop`: `M1/check-probe-runs` (8 findings, 1 must-fix; the
  cycle 13 false fail was the runner's 16-round limit on failed builds; the comparator's tests no
  longer build the real probes). `area-loop` on five baseline areas (71 findings, 22 must-fix):
  `Foundation/NumberFormatter` merged in the run; `JSONDecoder`, `JSONEncoder` and `URL` came back
  lost after review and fix because helpers gave up on judges that ran past 600 s, and the
  supervisor merged the three through `harness/merge-request` (baseline gate); `DateFormatter` was
  sent back (NO_GOLDEN: its goldens were never committed), recorded as one failure and restored
  in the shard for review. 197 more public probes fail on Linux (NumberFormatter 144, JSONDecoder
  10, JSONEncoder 2, URL 41): in `docs/known-gaps.md`, queued under `## M4`; one JSONEncoder probe
  is quarantined. Queued: `M1/runner-exclusion-reuse`, `M1/area-loop-long-commands`.

- 2026-11-24 (cycle 13): four workflow runs, eight units merged; `make check` passed in the merge queue for each, and
  failed once of two runs on main afterwards on a test that passes alone (`M1/check-probe-runs`).
  `task-loop`: `M1/ratchet-on-main` (8 findings, 2 must-fix; the merge queue commits the
  comparator's record after a gate). `area-loop` on four baseline areas (46 findings, 10 must-fix,
  all fixed): `Foundation/Date` merged; the record commit it caused broke a runner test on main,
  so `Foundation/String` and `Foundation/Data` came back `sendback` and `Foundation/Calendar`
  `refused` (api-docs conflict). `burndown` `M1/runner-test-tracked-record` repaired main (7, 1);
  `task-loop` `M1/api-docs-merge` added the entry-wise merge driver (10, 1); the supervisor put
  String and Data back in the shard and merged the three areas through the baseline gate
  (ADR-0021; no failure recorded). 85 more public probes fail on Linux (String 26, Data 14,
  Date 22, Calendar 23): in `docs/known-gaps.md`, queued under `## M4`. R59-R61 added to
  `RULEBOOK.md` from the cycle 11 trial. Cycle 12 ended after 7 minutes with nothing done.
