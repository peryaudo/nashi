# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-11-30
Last updated: 2026-11-30 (cycle 44, launched)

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
  scope full: that is cycle 44's line in `harness/full-check.jsonl` (ADR-0028). The full
  check stays every cycle (the failed line of cycle 39 is among the last eight).
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: run `harness/merge-request --json` again in the shard (step 7).
- M3: nineteen areas merged, API coverage 100.0% (1399 of 1399). Fuzzing: seeds 0 to
  99999 run, every diff fixed, nine regression cases. Left: the confirming `fuzz-5`
  (seeds 0 to 39999 on one tree), the open narrow lines of `## M3`, then
  `M3/retrospective`.
- M4 runs beside M3 and first (PROMPT_AMENDMENTS item 30): the supervisor takes the
  lines of `## M4` top to bottom itself; `tools/next-work` reads only `## M3`.
- `harness/review-findings.jsonl`, `docs/known-gaps.md` and `DECISIONS.md` are over
  their budgets: nothing in them meets the pruning rule of step 10 until M3 completes.
- A cycle the supervisor loop kills at 12 hours leaves no record: keep to three runs,
  launch nothing late, and read `harness/state/merge-log.jsonl` and the run's
  `journal.jsonl` (under the dead session's `subagents/workflows/`) to record it.

- Cycle 44 (2026-11-30): recorded cycle 43. `Combine/fuzz-4` (seeds 70000 to 99999) was
  clean: 30,000 cases, 0 diffs, one input that ended the simulator's host (s94038) and
  one unstable (s83169). In flight in shard-0: `area-loop` with `Foundation/NSNumber`
  (baseline, trial; run `wf_e77a13b7-35b`; the unit's memo and 523 probes were already
  in the shard) and `task-loop` with `Combine/fuzz-exclusions` for those two cases
  (critical, run `wf_3de69609-733`). This is the cycle's third run: launch no more.

## Next three things

1. M4 first: `Foundation/NSNumber`, then `Foundation/NSError` and
   `Foundation/NotificationCenter` (baseline, trial; one Foundation area at a time: all
   edit `api-docs/Foundation.json`), then read the trial's findings, amend `RULEBOOK.md`
   and the prompts, and launch `M4/probe-stage-on-target` (`task-loop`, critical; it
   ends the baseline for `Foundation`, so no baseline area may be in flight when it
   merges).
2. Beside it `Combine/fuzz-exclusions` and then `Combine/fuzz-5` (`fuzz-loop`; the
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

## Recently completed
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

- 2026-11-30 (cycle 41, no stop at a usage limit): three workflow runs, four units merged
  with one reviewer each. The full `make check` passed on `887b54da`. `Combine/Sequence`
  (`area-loop`, R64 regeneration): `Optional.Publisher.output(in:)` traps where the
  simulator's process ended; 6 findings, none must-fix. `Combine/fuzz-exclusions`
  (`task-loop`): the generator keeps out the inputs that end the host and places cancel
  and completion anywhere; 6 findings, none must-fix. `M3/fuzz-loop-area` (`task-loop`):
  each group's fix is judged by its area and the cases are submitted after them; 10
  findings, 2 must-fix fixed, 2 out of scope (the statuses went into `harness/CYCLE.md`,
  the judge on main into the next task). `M3/regressions-in-gate` (`task-loop`): the
  ratchet, the gate and the merge queue run the regression cases; 6 findings, 1 must-fix
  fixed.
