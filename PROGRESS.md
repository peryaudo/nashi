# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-25
Last updated: 2026-11-25 (cycle 18)

## In progress

- No workflow is running. `shard-0` holds no unmerged unit. The 20 target-app clones (1.9 GB,
  gitignored) exist only under `shard-0/apps/`.
- M2: the unpatched compiler is built. `$NASHI_TOOLCHAIN_DIR` (`~/.cache/nashi-toolchain`) holds
  the 44 pinned checkouts and `build/` (7.4 GiB; swiftc at `build/nashi/swift-linux-aarch64/bin`).
  The host has no `uuid-dev`: every start of `toolchain/build` needs `CMAKE_INCLUDE_PATH` and
  `CMAKE_LIBRARY_PATH` naming `usr/include` and `usr/lib/aarch64-linux-gnu` below
  `~/.cache/nashi-toolchain-host/uuid-dev` (`toolchain/README.md`, "What the host must have"),
  until the human installs the package (NOTES_FOR_HUMAN, cycle 18). Say so in the description
  of every item that starts a build.
- M3 beside M2: the `Combine` target exists (no symbol yet); a probe may `import Combine`.

## Next three things

1. `M2/toolchain-target` (`task-loop`, alone among the toolchain items: its paths overlap those
   of the later ones): the patch series for the custom target. A full build is 1 h 22 min, an
   incremental one after LLVM about 40 min. `M2/acceptance-in-check` (shares only `Makefile`
   with nothing in flight now) can run beside it.
2. The Combine trial (§4.6, M3 beside M2): `area-loop` on `Combine/Protocols` alone first (the
   other two trial areas build on its types), then `Combine/Sink` and `Combine/Subjects`
   together. Ordinary gate, `baseline: false`, oracle needed.
3. Then `M2/objc4-elf` and `M2/blocks-runtime` (both under `ThirdParty/`: narrow the paths or run
   one at a time). Rework takes one slot in three: `M1/implementer-commit-mark`,
   `M1/r2-exists-status`, `M1/judge-hardening`. `make check` takes about 20 minutes; run it in
   the background. Two units of one shard must not run at once when each runs `make check`
   there: an uncommitted file of one fails the other's judges (cycle 18, `M3/combine-target`
   lost once). Reword license markers quoted in findings before appending them to the log
   (`docs/known-gaps.md`, Harness). `rule-amend` has not run since before cycle 16; only
   catch-all kinds are over five (PROMPT_AMENDMENTS item 22(c)).

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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

