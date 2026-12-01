# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-01
Last updated: 2026-12-01 (cycle 45, closed)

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
  scope full, then `8dc9b824`, and in cycle 45 `01036498` and `9411ddf5` (ADR-0028); the
  full `make check` of cycle 45 ran on `6b739a41`, and passed. The full check stays
  every cycle (the failed line of cycle 39 is among the last eight).
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: run `harness/merge-request --json` again in the shard (step 7).
- M3: nineteen areas merged, API coverage 100.0% (1399 of 1399). Fuzzing: seeds 0 to
  99999 run, every diff fixed, the generator has rules X11 to X15. `fuzz-5` (seeds 0 to
  39999) found one more diff, s12049, fixed in cycle 45. Left: the confirming `fuzz-6`
  (seeds 0 to 99999 on one tree; the simulator's side comes from the oracle cache, the
  40,000 cases of `fuzz-5` took under half an hour), the narrow lines, then
  `M3/retrospective`.
- M4 runs beside M3 and first (PROMPT_AMENDMENTS item 30): the supervisor takes the
  lines of `## M4` top to bottom itself; `tools/next-work` reads only `## M3`, though
  `tools/next-work --record <id> ok` ticks a line of `## M4` as well.
- The oracle runner launches the host again, three times in all, when `simctl launch`
  refuses ("Unable to establish FIFO ... File exists"; `M4/oracle-launch-retry`, cycle
  45). A job that still stops with that text has spent the bound: do not launch the item
  again at once, look at the job's log first.
- `harness/review-findings.jsonl`, `docs/known-gaps.md` and `DECISIONS.md` are over
  their budgets: nothing in them meets the pruning rule of step 10 until M3 completes.
- A cycle the supervisor loop kills at 12 hours leaves no record: keep to three runs,
  launch nothing late, and read `harness/state/merge-log.jsonl` and the run's
  `journal.jsonl` (under the dead session's `subagents/workflows/`) to record it.

## Next three things

1. M4 first (`Foundation/NSNumber` and `Foundation/NSError` merged as baseline areas,
   their implementing lines wait for the probe stage): `Foundation/NotificationCenter`
   (baseline, the third trial area; one Foundation area at a time: all edit
   `api-docs/Foundation.json`), then read the trial's findings (recurring in both
   reviews: probes that check several members, R19; holdout that leaves memo items
   without a probe; fewer than three probes for a symbol; a memo not brought up to date
   with its goldens), amend `RULEBOOK.md` and the prompts, and launch
   `M4/probe-stage-on-target` (`task-loop`, critical; it ends the baseline for
   `Foundation`, so no baseline area may be in flight when it merges).
2. Beside it `Combine/fuzz-6` (`fuzz-loop`; the supervisor passes `seedStart` 0 and
   `seedEnd` 99999 from the BACKLOG line). A batch the simulator refuses (`fuzz-failed`,
   status 4) went through when the id was launched again. `simulatorCrashes` in a
   result become a new `Combine/fuzz-exclusions` line, which runs before the next fuzz
   unit. A diff means one more confirming line after its fix.
3. Rework takes at most one slot in three: the R64 regenerations (`Combine/Filtering`,
   `Protocols`, `Buffering`; two Combine areas never together, and none beside a fuzz
   unit, whose paths are all of `Sources/Combine/`), the bounding probes of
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

Tokens per role, cycle 45, record not final (input / cache creation / cache read / output):
- supervisor, claude-fable-5-2: 146 / 890.1k / 7.46M / 24.9k
- nashi-fixer, claude-opus-5-5: 74 / 112.9k / 1.92M / 9.9k
- nashi-fixer-critical, claude-fable-5-2: 52 / 73.3k / 1.59M / 10.9k
- nashi-helper, claude-opus-5-5: 316 / 836.1k / 5.70M / 51.5k
- nashi-helper-critical, claude-opus-5-5: 74 / 148.3k / 1.39M / 9.6k
- nashi-implementer, claude-opus-5-5: 34 / 62.1k / 789.6k / 5.3k
- nashi-implementer-critical, claude-fable-5-2: 74 / 124.0k / 3.69M / 24.9k
- nashi-probe-author, claude-opus-5-5: 214 / 412.0k / 9.38M / 116.0k
- nashi-reviewer, claude-fable-5-2: 84 / 323.8k / 3.79M / 39.1k
- nashi-spec-author, claude-fable-5-2: 78 / 247.2k / 4.21M / 61.2k

## Recently completed
- 2026-12-01 (cycle 45, no stop at a usage limit, about 5.5 hours): five workflow
  launches, four units merged with one reviewer each. `Combine/fuzz-5` (`fuzz-loop`,
  seeds 0 to 39999): one diff, s12049, fixed and merged (`replaceError` delivers its
  held replacement and the end at every request after a failure without demand; 5
  findings, 1 must-fix fixed: a guard against re-entry), then the regression case.
  `Foundation/NSError` (`area-loop`, baseline, second trial area of M4): two runs ended
  `oracle-refused` (status 4, simctl refused a launch), the third merged: 209 public
  and 52 holdout probes with goldens, 80 public probes fail against the toolchain's
  Foundation (`docs/known-gaps.md`); 11 findings, 2 must-fix fixed (default texts that
  held the host's module name). `M4/oracle-launch-retry` (`task-loop`, critical): the
  runner launches again when simctl refuses; 7 findings, 1 must-fix fixed.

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
