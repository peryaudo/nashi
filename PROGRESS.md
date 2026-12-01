# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-11-30
Last updated: 2026-12-01 (cycle 44, closed)

## In progress

- The build daemon builds the package with the official toolchain and then every module
  of `Sources/` for `<arch>-nashi-linux-gnu` with Nashi's compilers; the probes still run
  against the first build (ADR-0036; `M4/probe-stage-on-target` is queued under `## M4`).
  Nashi's `Foundation` for the target now exports swift-foundation's value types
  (ADR-0041).
- The shared toolchain tree is built from main's 23 patches (`toolchain/patches/swift/`,
  Swift 6.4.3). Do not start two jobs of `toolchain/build` during one `make check`. The
  runtime is objc4-951.7 as `libobjc.so.A`, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The judges run by change (`tools/check-scope`). The merge queue judged `8689158b` at
  scope full, and then `8dc9b824`, main's last judged commit (ADR-0028). The full
  check stays every cycle (the failed line of cycle 39 is among the last eight).
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: run `harness/merge-request --json` again in the shard (step 7).
- M3: nineteen areas merged, API coverage 100.0% (1399 of 1399). Fuzzing: seeds 0 to
  99999 run, every diff fixed, nine regression cases; the generator has rules X11 to
  X15. Left: the confirming `fuzz-5` (seeds 0 to 39999 on one tree; nothing shows zero
  diffs for seeds 40000 to 99999 on the last generator either), the narrow lines, then
  `M3/retrospective`.
- M4 runs beside M3 and first (PROMPT_AMENDMENTS item 30): the supervisor takes the
  lines of `## M4` top to bottom itself; `tools/next-work` reads only `## M3`.
- `harness/review-findings.jsonl`, `docs/known-gaps.md` and `DECISIONS.md` are over
  their budgets: nothing in them meets the pruning rule of step 10 until M3 completes.
- A cycle the supervisor loop kills at 12 hours leaves no record: keep to three runs,
  launch nothing late, and read `harness/state/merge-log.jsonl` and the run's
  `journal.jsonl` (under the dead session's `subagents/workflows/`) to record it.

## Next three things

1. M4 first (`Foundation/NSNumber` merged as a baseline area in cycle 44, its
   implementing line waits for the probe stage): `Foundation/NSError` and then
   `Foundation/NotificationCenter` (baseline, trial; one Foundation area at a time: all
   edit `api-docs/Foundation.json`), then read the trial's findings, amend `RULEBOOK.md`
   and the prompts, and launch `M4/probe-stage-on-target` (`task-loop`, critical; it
   ends the baseline for `Foundation`, so no baseline area may be in flight when it
   merges).
2. Beside it `Combine/fuzz-5` (`fuzz-loop`; the
   supervisor passes `seedStart` and `seedEnd` from the BACKLOG line). 30,000 cases take
   over four hours. A batch the simulator refuses (`fuzz-failed`, status 4) went
   through when the id was launched again. `simulatorCrashes` in a result become a new
   `Combine/fuzz-exclusions` line, which runs before the next fuzz unit.
3. Rework takes at most one slot in three: the R64 regenerations (`Combine/Filtering`,
   `Protocols`, `Buffering`; two Combine areas never together), the bounding probes of
   `Combine/Timing` (probes only: needs a memo change first, ADR-0039),
   `M2/quarantine-holdout-path`, the three `M1/*` tasks. A run cut off by a usage limit
   is `lost`: resume it with `resumeFromRunId`. The task output file of a workflow is
   JSON with the items under `result`. A Bash command that both names a judge output
   (`STATUS.json`, `PASSING.txt`) and opens or writes a file is rejected by the hook:
   read those with `jq` or `wc` in a command of their own. A workflow changed during a
   cycle is launched by `scriptPath` of the file on main.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 44, record not final (input / cache creation / cache read / output):
- supervisor, claude-fable-5-2: 110 / 709.1k / 7.44M / 26.7k
- nashi-fixer, claude-opus-5-5: 52 / 63.9k / 1.40M / 6.3k
- nashi-fixer-critical, claude-fable-5-2: 28 / 165.8k / 542.0k / 4.8k
- nashi-helper, claude-opus-5-5: 168 / 507.0k / 2.96M / 30.8k
- nashi-helper-critical, claude-opus-5-5: 70 / 117.9k / 1.32M / 9.3k
- nashi-implementer-critical, claude-fable-5-2: 130 / 164.5k / 8.32M / 46.2k
- nashi-probe-author, claude-opus-5-5: 92 / 166.6k / 3.40M / 26.0k
- nashi-reviewer, claude-fable-5-2: 60 / 345.2k / 3.26M / 42.1k

## Recently completed
- 2026-12-01 (cycle 44, no stop at a usage limit, 3.8 hours): three workflow runs,
  two units merged with one reviewer each, after recording cycle 43. The merge queue
  judged `8689158b` and `8dc9b824` at scope full. `Combine/fuzz-4` (`fuzz-loop`, seeds
  70000 to 99999): clean, 30,000 cases. `Foundation/NSNumber` (`area-loop`, baseline,
  first trial area of M4): 386 public and 105 holdout probes with goldens, 95 public
  probes fail against the toolchain's Foundation (`docs/known-gaps.md`); 12 findings,
  none must-fix. `Combine/fuzz-exclusions` (`task-loop`, critical): rules for s94038
  (X15) and s83169 (X14); 7 findings, none must-fix.

- 2026-11-30 (cycle 43, cut off at the 12-hour timeout, recorded by cycle 44 from the
  merge log): nine workflow runs, eleven units merged with one reviewer each. The full
  `make check` passed on `8bf0c77a`. `Combine/fuzz-exclusions` twice (X12 to X14, then
  X13 widened for s49849), `M3/area-loop-no-implementation`, `Combine/Sink`,
  `M3/helper-critical-opus`, `M3/usage-per-role`, `Combine/fuzz-3` (seeds 40000 to
  69999: 2 groups fixed, three regression cases), `M4/foundation-value-types`
  (swift-foundation built for the target, ADR-0041; 9 findings, 2 must-fix fixed),
  `M4/oracle-build-blame` (a run decides every probe; 9 findings, 2 must-fix fixed).
  `Foundation/NSNumber` ended `oracle-refused` (status 4) and stayed in the shard.

- 2026-11-30 (cycle 42, no stop at a usage limit): three workflow runs, five units
  merged with one reviewer each. The full `make check` passed on `164d45b2`.
  `Combine/fuzz-1` (`fuzz-loop`, seeds 0 to 9999): clean. `Combine/fuzz-2` (seeds 10000
  to 39999): the first run was `fuzz-failed` (the simulator refused a batch), the second
  found 5 diffs in four groups, all merged: a reducing operator and `first()` keep a
  result that waits for the first request across `cancel()`, `replaceError` keeps its
  pending replacement likewise, `combineLatest` delivers no tuple from inside its own
  delivery; 14 findings, 1 must-fix (a memo ahead of the code of another group, closed
  by the order of the merges). Four inputs that end the simulator's host and one
  unstable case are queued as generator exclusions.
