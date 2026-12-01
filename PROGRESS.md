# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-01
Last updated: 2026-12-01 (cycle 47, closed)

## In progress

- The build daemon builds the package with the official toolchain, then every module of
  `Sources/` for `<arch>-nashi-linux-gnu`, then (third step, `M4/probekit-on-target`,
  merged in cycle 47) ProbeKit's core and the probe host for the target, and runs
  ProbeKit's self-probes against that build; the probes still run against the first
  build. Next is `M4/probe-stage-on-target` with `conformance/TARGET_AREAS.txt`
  (ADR-0042, PROMPT_AMENDMENTS item 31).
- The shared toolchain tree is built from main's 23 patches (Swift 6.4.3). Do not start
  two jobs of `toolchain/build` during one `make check`. Runtime: objc4-951.7, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The judges run by change (`tools/check-scope`). The full check of cycle 47 passed on
  `a218a8b8` (`harness/state/full-check-pass`, the line in `harness/full-check.jsonl`).
  Main has moved since (`M4/probekit-on-target` at scope full, `Foundation/NSString`
  narrowed): cycle 48 runs it again. The last eight lines all pass with nothing missed
  and count 17 narrowed merges; it stays every cycle until they count 20.
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: commit state only when no unit is at the queue.
- M3: nineteen areas merged, API coverage 100.0%. `Combine/fuzz-6` (seeds 0 to 99999)
  found one diff, s50319 (`merge`), fixed; the confirming `Combine/fuzz-7` is queued.
  Then the narrow lines and `M3/retrospective`.
- M4 runs beside M3 and first (item 30): the supervisor takes the lines of `## M4` top to
  bottom itself; `tools/next-work --record <id> ok` ticks a line of `## M4` as well.
  Four baseline areas are merged (NSNumber, NSError, NotificationCenter, NSString); each
  has its implementing line, which waits for `M4/probe-stage-on-target`.
- A baseline area whose holdout is not a sample of the public set is sent back by the
  gate (NSString, first run of cycle 47: public 76%, holdout 60%); the second run passed.
- A job that stops with simctl's "Unable to establish FIFO" has spent three launches:
  read the job's log before launching the item again.
- `harness/review-findings.jsonl`, `docs/known-gaps.md` and `DECISIONS.md` are over
  their budgets: nothing in them meets the pruning rule of step 10 until M3 completes.
- A cycle the supervisor loop kills at 12 hours leaves no record: keep to three runs and
  read `harness/state/merge-log.jsonl` and the run's `journal.jsonl` to record it.

## Next three things

1. M4 first: `M4/probe-stage-on-target` (`task-loop`, critical; it edits `tools/conform`,
   the build daemon and `harness/merge-request`, so no fuzz unit beside it), and beside it
   `Foundation/NSAttributedString` (`area-loop`, baseline; one Foundation area at a time).
   Then `Foundation/RunLoop` as the first implementing line, then the implementing lines
   of NSNumber, NSError, NotificationCenter and NSString.
2. `Combine/fuzz-7` (`fuzz-loop`, seeds 0 to 99999 from the BACKLOG line), once
   `M4/probe-stage-on-target` is no longer in the shard. A `fuzz-failed` batch went
   through when launched again. `simulatorCrashes` become a `Combine/fuzz-exclusions`
   line; a diff means one more confirming line after its fix.
3. Rework takes at most one slot in three: the R64 regenerations (`Combine/Filtering`,
   `Protocols`, `Buffering`; never two Combine areas together, none beside a fuzz unit),
   `Combine/Timing` (probes only), `M2/quarantine-holdout-path`, the three `M1/*` tasks.
   A run cut off by a usage limit is `lost`: resume with `resumeFromRunId`. A Bash command
   that names a judge output (`STATUS.json`, `PASSING.txt`) and opens or writes a file is
   rejected by the hook: read those with `jq` or `wc` alone.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 47, record not final (input / cache creation / cache read / output):
- supervisor, claude-fable-5-2: 118 / 373.5k / 4.55M / 15.9k
- nashi-fixer, claude-opus-5-5: 142 / 125.9k / 4.03M / 18.4k
- nashi-fixer-critical, claude-fable-5-2: 62 / 71.0k / 1.90M / 6.5k
- nashi-helper, claude-opus-5-5: 280 / 788.9k / 5.10M / 55.0k
- nashi-helper-critical, claude-opus-5-5: 112 / 92.6k / 2.36M / 14.5k
- nashi-implementer-critical, claude-fable-5-2: 172 / 893.1k / 16.66M / 107.7k
- nashi-probe-author, claude-opus-5-5: 382 / 746.0k / 24.86M / 251.6k
- nashi-reviewer, claude-fable-5-2: 140 / 624.3k / 9.30M / 78.6k
- nashi-spec-author, claude-fable-5-2: 118 / 438.2k / 8.22M / 112.3k

## Recently completed
- 2026-12-01 (cycle 47, no stop at a usage limit, about 7.7 hours): three workflow runs,
  two units merged with one reviewer each. `M4/probekit-on-target` (`task-loop`,
  critical): ProbeKit's core and the probe host build for the target as the build
  daemon's third step; 8 findings, none must-fix. `Foundation/NSString` (`area-loop`,
  baseline): the first run was sent back by the gate (public 268 of 354, holdout 54 of
  90) and reverted; the second merged with 1283 public and 341 holdout probes with
  goldens, 298 public probes fail against the toolchain's Foundation; 11 findings, none
  must-fix. `Combine/fuzz-7` was not launched (the build daemon was being edited).
- 2026-12-01 (cycle 46, no stop at a usage limit, about 3.5 hours): three workflow runs,
  three units merged with one reviewer each. `Foundation/NotificationCenter` (`area-loop`,
  baseline, third trial area of M4): 151 public and 38 holdout probes with goldens, 35
  public probes fail against the toolchain's Foundation; 14 findings, 2 must-fix fixed
  (goldens that rested on a freed address taken again; R67). `Combine/fuzz-6`
  (`fuzz-loop`, 100,000 cases): one diff, s50319, fixed (an arriving `merge` element
  passes a kept one; 5 findings, 1 must-fix fixed), then the regression case.
  `M4/probe-stage-on-target` (`task-loop`): `lost`, nothing committed; split by ADR-0042.

- 2026-12-01 (cycle 45): four units merged. `Combine/fuzz-5` (one diff, s12049, fixed),
  `Foundation/NSError` (baseline, 209 public and 52 holdout probes, 80 fail on Linux),
  `M4/oracle-launch-retry`.

- 2026-12-01 (cycle 44): two units merged. `Combine/fuzz-4` clean, `Foundation/NSNumber`
  (baseline, 386 public and 105 holdout probes, 95 fail on Linux), `Combine/fuzz-exclusions`.

- 2026-11-30 (cycle 43, cut off at 12 hours): eleven units merged, among them
  `Combine/fuzz-3`, `M4/foundation-value-types` (ADR-0041), `M4/oracle-build-blame`.
