# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-01
Last updated: 2026-12-01 (cycle 46, closed)

## In progress

- The build daemon builds the package with the official toolchain and then every module
  of `Sources/` for `<arch>-nashi-linux-gnu`; the probes still run against the first
  build. The probe stage moves to the target area by area (ADR-0042, PROMPT_AMENDMENTS
  item 31): `M4/probekit-on-target`, then `M4/probe-stage-on-target` with
  `conformance/TARGET_AREAS.txt`; the old one-step task came back `lost` in cycle 46
  (its queue was circular) and nothing of it is in the shard.
- The shared toolchain tree is built from main's 23 patches (Swift 6.4.3). Do not start
  two jobs of `toolchain/build` during one `make check`. Runtime: objc4-951.7, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The judges run by change (`tools/check-scope`). The full check of cycle 46 is the merge
  queue's run at scope full on `dae21832` (`harness/state/full-check-pass`); it stays
  every cycle (the failed line of cycle 39 is among the last eight until cycle 47's run).
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: commit state only when no unit is at the queue.
- M3: nineteen areas merged, API coverage 100.0%. `Combine/fuzz-6` (seeds 0 to 99999)
  found one diff, s50319 (`merge`), fixed; the confirming `Combine/fuzz-7` is queued.
  Then the narrow lines and `M3/retrospective`.
- M4 runs beside M3 and first (item 30): the supervisor takes the lines of `## M4` top to
  bottom itself; `tools/next-work --record <id> ok` ticks a line of `## M4` as well. The
  trial of three baseline areas is done (NSNumber, NSError, NotificationCenter); its
  findings gave R67, the other recurring ones already have rules (R19, R26, R27, R59,
  R63, the last for the implementer, who does not run in a baseline area).
- A job that stops with simctl's "Unable to establish FIFO" has spent three launches:
  read the job's log before launching the item again.
- `harness/review-findings.jsonl`, `docs/known-gaps.md` and `DECISIONS.md` are over
  their budgets: nothing in them meets the pruning rule of step 10 until M3 completes.
- A cycle the supervisor loop kills at 12 hours leaves no record: keep to three runs and
  read `harness/state/merge-log.jsonl` and the run's `journal.jsonl` to record it.

## Next three things

1. M4 first: `M4/probekit-on-target` (`task-loop`, critical; paths in `conformance/ProbeKit/`
   and the build daemon), and beside it `Foundation/NSString` (`area-loop`, baseline; its
   paths are the memo, api-docs and probes; one Foundation area at a time). Then
   `M4/probe-stage-on-target`, then `Foundation/RunLoop` as the first implementing line.
2. `Combine/fuzz-7` (`fuzz-loop`, seeds 0 to 99999 from the BACKLOG line), not beside a
   task that edits `tools/conform` or the build daemon in the same shard. A `fuzz-failed`
   batch went through when launched again. `simulatorCrashes` become a
   `Combine/fuzz-exclusions` line; a diff means one more confirming line after its fix.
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

Tokens per role, cycle 46, record not final (input / cache creation / cache read / output):
- supervisor, claude-fable-5-2: 78 / 397.5k / 3.37M / 19.0k
- nashi-fixer, claude-opus-5-5: 102 / 105.1k / 2.63M / 11.9k
- nashi-helper, claude-opus-5-5: 310 / 570.3k / 5.76M / 45.8k
- nashi-helper-critical, claude-opus-5-5: 4 / 35.6k / 33.4k / 607
- nashi-implementer, claude-opus-5-5: 46 / 74.0k / 1.30M / 8.7k
- nashi-implementer-critical, claude-fable-5-2: 24 / 84.4k / 641.9k / 7.3k
- nashi-probe-author, claude-opus-5-5: 142 / 297.4k / 7.46M / 98.1k
- nashi-reviewer, claude-fable-5-2: 46 / 272.0k / 2.06M / 34.8k
- nashi-spec-author, claude-fable-5-2: 62 / 221.5k / 2.84M / 50.6k

## Recently completed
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

- 2026-11-30 (cycle 42): five units merged. `Combine/fuzz-1` clean, `Combine/fuzz-2` found
  5 diffs in four groups, all fixed.
