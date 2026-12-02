# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-01
Last updated: 2026-12-01 (cycle 49, closed)

## In progress

- The build daemon builds the package with the official toolchain, every module of
  `Sources/` for `<arch>-nashi-linux-gnu`, ProbeKit's core and the probe host for the
  target, and the probes of the areas listed in `conformance/TARGET_AREAS.txt` for the
  target. The list is empty: the unit that implements an area adds its line
  (PROMPT_AMENDMENTS item 31). `STATUS.json` (`status` 2) marks the build an area was
  judged on, and `make check` runs `tools/conform --target-areas` (cycle 49).
- The shared toolchain tree is built from main's 23 patches (Swift 6.4.3). Do not start
  two jobs of `toolchain/build` during one `make check`. Runtime: objc4-951.7, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The full check is every fourth cycle, at a milestone completion, and in the cycle after
  a commit that changes a judge (item 32, `harness/CYCLE.md` step 4). Cycle 49 ran none
  and changed judges (`tools/conform`, `tools/comparator/**`, `Makefile`; main at
  `c000d1b2`, each merge judged by the queue's full `make check`): cycle 50 runs it. The
  last line of `harness/full-check.jsonl` is the pass of cycle 48 on `5b030a4e`. A full
  run on main collides with any merge that lands under it (ADR-0040, ADR-0044): start it
  only when nothing is at the merge queue.
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: commit state only when no unit is at the queue.
- `M4/conform-reads-probes-once` merged (cycle 49): the ratchet reads the tree once in a
  run; the times before and after are in `tools/comparator/README.md`. A critical
  `task-loop` unit still took 3 to 4.5 hours in cycle 49: two runs fill a cycle.
- `M4/baseline-holdout-gap` merged (cycle 49): `area-loop` measures the holdout gap of a
  baseline area after the oracle stage and has the holdout drawn again, at most twice
  (results carry `holdoutRedraws`). Baseline areas may be launched again.
  `Foundation/NSAttributedString` has one failure and the flag `sendback`; its unit was
  reverted in the shard (`reverted: true`).
- M3: nineteen areas merged, API coverage 100.0%. `Combine/fuzz-6` (seeds 0 to 99999)
  found one diff, s50319 (`merge`), fixed; the confirming `Combine/fuzz-7` is queued.
  Then the narrow lines and `M3/retrospective`.
- M4 runs beside M3 and first (item 30): the supervisor takes the lines of `## M4` top to
  bottom itself; `tools/next-work --record <id> ok` ticks a line of `## M4` as well.
  Four baseline areas are merged (NSNumber, NSError, NotificationCenter, NSString); each
  has its implementing line, which can run now.
- A job that stops with simctl's "Unable to establish FIFO" has spent three launches:
  read the job's log before launching the item again.
- `BACKLOG.md`, `NOTES_FOR_HUMAN.md`, `harness/review-findings.jsonl`,
  `docs/known-gaps.md` and `DECISIONS.md` are over their budgets: nothing in them meets
  the pruning rule of step 10 until M3 completes (BACKLOG holds open lines only).
- A cycle the supervisor loop kills at 12 hours leaves no record: keep to three runs and
  read `harness/state/merge-log.jsonl` and the run's `journal.jsonl` to record it.

## Next three things

1. Step 4 first: the full `make check` on main in the background, before any unit is at
   the merge queue. Then M4: `Foundation/RunLoop` (`area-loop`, critical by
   `Sources/Foundation/RunLoop/`, not baseline; the first implementing line, it adds its
   line to `conformance/TARGET_AREAS.txt`). One Foundation area at a time.
2. Beside it, `Combine/fuzz-7` (`fuzz-loop`, seeds 0 to 99999 from the BACKLOG line): no
   unit in the shard edits the build daemon or `tools/conform` now.
3. Then the implementing lines of NSNumber, NSError, NotificationCenter and NSString,
   `Foundation/NSAttributedString` again (baseline, sendback) and the collections. Rework
   takes at most one slot in three: the R64 regenerations (`Combine/Filtering`,
   `Protocols`, `Buffering`; never two Combine areas together, none beside a fuzz unit),
   `M2/quarantine-holdout-path`, the `M1/*` tasks. A run cut off by a usage limit or an
   agent without an answer is `lost`: resume with `resumeFromRunId`. A Bash command that
   names a judge output (`STATUS.json`, `PASSING.txt`) and opens or writes a file is
   rejected by the hook: read those with `jq` or `wc` alone.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 49, record not final (input / cache creation / cache read / output):
- supervisor, claude-fable-5-2: 76 / 535.8k / 3.08M / 10.8k
- nashi-fixer-critical, claude-fable-5-2: 110 / 561.3k / 2.85M / 21.3k
- nashi-helper-critical, claude-opus-5-5: 170 / 364.0k / 3.11M / 22.3k
- nashi-implementer-critical, claude-fable-5-2: 426 / 2.20M / 39.80M / 249.1k
- nashi-reviewer, claude-fable-5-2: 64 / 301.5k / 1.98M / 50.7k

## Recently completed
- 2026-12-01 (cycle 49, no stop at a usage limit, about 8 hours): two `task-loop` runs,
  three critical units merged with one reviewer each, no full check due.
  `M4/conform-reads-probes-once` (9 findings) and `M4/baseline-holdout-gap` (8 findings),
  none must-fix; `M4/status-records-build` (6 findings, 2 must-fix, both fixed in the
  unit: `make check` runs `tools/conform --target-areas`). Open points are in
  `docs/known-gaps.md` under "Harness".
- 2026-12-01 (cycle 48, no stop at a usage limit, about 5 hours): three workflow runs
  and one resumed, two units merged with one reviewer each. `M4/probe-stage-on-target`
  (`task-loop`, critical): the probes of listed areas are built and judged on the target,
  the list starts empty; 9 findings, 1 must-fix out of scope (STATUS.json does not record
  the build; queued as `M4/status-records-build`). `Combine/Timing` (`area-loop`, probes
  only): 15 public and 4 holdout probes bound `timeout` over `ImmediateScheduler`; 7
  findings, none must-fix. `Foundation/NSAttributedString` (`area-loop`, baseline): lost
  at the fixer, resumed, then sent back by the gate and reverted (ADR-0043). The first
  full check collided with the Timing merge, the second passed (ADR-0044). Queued by the
  human's instructions: `M4/conform-reads-probes-once`, `M4/baseline-holdout-gap`.
- 2026-12-01 (cycle 47): two units merged. `M4/probekit-on-target`, `Foundation/NSString`
  (baseline, second run; 1283 public and 341 holdout probes, 298 fail on Linux).

- 2026-12-01 (cycle 46): three units merged. `Foundation/NotificationCenter` (baseline,
  151 public and 38 holdout probes, 35 fail on Linux), `Combine/fuzz-6` (one diff,
  s50319, fixed); `M4/probe-stage-on-target` lost and split by ADR-0042.

- 2026-12-01 (cycle 45): four units merged. `Combine/fuzz-5` (one diff, s12049, fixed),
  `Foundation/NSError` (baseline, 209 public and 52 holdout probes, 80 fail on Linux),
  `M4/oracle-launch-retry`.
