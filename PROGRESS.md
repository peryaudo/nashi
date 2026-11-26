# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-25
Last updated: 2026-11-25 (cycle 19)

## In progress

- No workflow is running. `shard-0` holds no unmerged unit. The 20 target-app clones (1.9 GB,
  gitignored) exist only under `shard-0/apps/`.
- M2: the patched compiler is built. `toolchain/patches/swift/` holds three patches (the triple
  `<arch>-nashi-linux-gnu`: platform name `nashi`, `os(iOS)` true, ObjC interop on by default);
  `toolchain/build` applies them to a copy `$NASHI_TOOLCHAIN_DIR/swift-nashi` and builds from it
  (`~/.cache/nashi-toolchain`, record `build/nashi-built.json`). No standard library for the
  target yet. The host has no `uuid-dev`: every start of `toolchain/build` needs
  `CMAKE_INCLUDE_PATH` and `CMAKE_LIBRARY_PATH` naming `usr/include` and
  `usr/lib/aarch64-linux-gnu` below `~/.cache/nashi-toolchain-host/uuid-dev`
  (`toolchain/README.md`, "What the host must have"). Say so in the description of every item
  that starts a build.
- While any `toolchain/build` job runs, and after a failed or killed one, `make check` fails in
  every worktree, main included (`test_target.py` needs `nashi-built.json`). Until
  `M2/check-during-build` has merged, run no other unit and no `make check` during a build.
- M3 beside M2: `Combine/Protocols` is merged (356 public probes on the ratchet list); the
  trial areas `Combine/Sink` and `Combine/Subjects` build on it.

## Next three things

1. `M2/check-during-build` (`task-loop`, alone: it removes the false fail above), then
   `M2/acceptance-in-check`. Toolchain items share paths (`toolchain/build`,
   `toolchain/tests/**`, `toolchain/patches/**`): one at a time.
2. The rest of the Combine trial (section 4.6): `area-loop` on `Combine/Sink` and
   `Combine/Subjects`, milestone `M3`, ordinary gate, `baseline: false`. Whether the two can
   share the shard in one run is not known: each runs judges there, so run them one after the
   other unless a build is the only judge in flight. The oracle answers; a first run that
   returns `waiting-for-oracle` leaves its job in `oracle/queue/`: wait until the daemon has
   emptied the queue, then launch `area-loop` again as a fresh run (a resume replays the cached
   answer). In cycle 19 this took two runs and the area merged. After the trial, read the three
   areas' findings and amend `RULEBOOK.md` and the prompts before the rollout; the recurring
   kind so far is behavior chosen by the implementation where no probe observes it.
3. Then `M2/objc4-elf`, `M2/target-availability`, `M2/blocks-runtime` (the last two overlap
   others in `toolchain/patches/**` and `ThirdParty/**`: narrow the paths or run one at a
   time). Rework takes one slot in three: `M1/implementer-commit-mark`, `M1/r2-exists-status`,
   `M1/judge-hardening`. `make check` takes about 20 minutes; run it in the background. Two
   units of one shard must not run at once when each runs `make check` there. Reword license
   markers quoted in findings before appending them to the log (`docs/known-gaps.md`,
   Harness). `rule-amend` has not run since before cycle 16; only catch-all kinds are over five
   (PROMPT_AMENDMENTS item 22(c)). A run cut off by a usage limit is `lost`: resume it with
   `resumeFromRunId` once the limit is reset; implement and review come from the cache.

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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
