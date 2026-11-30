# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-11-30
Last updated: 2026-11-30 (cycle 42, in flight)

## In progress

- Cycle 42 launched `Combine/fuzz-1` (`fuzz-loop`, seeds 0 to 9999, run `wf_d9f6a4a7-e90`)
  alone in shard-0 and the full check on `164d45b2`; if this line is still here at the
  start of a cycle, that cycle ended early: read the shard and the merge log for the unit
  before launching it again.
- The build daemon builds the package with the official toolchain and then every module
  of `Sources/` for `<arch>-nashi-linux-gnu` with Nashi's compilers; the probes still run
  against the first build (ADR-0036; `M4/probe-stage-on-target` is queued under `## M4`).
- The shared toolchain tree is built from main's 23 patches (`toolchain/patches/swift/`,
  Swift 6.4.3). Do not start two jobs of `toolchain/build` during one `make check`. The
  runtime is objc4-951.7 as `libobjc.so.A`, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The judges run by change (`tools/check-scope`). Cycle 41's full check passed on
  `887b54da`; the merge queue then judged `0842ff14` and `57cdda6c` (main's last judged
  commit) at scope full, `09731f7d` and `ddbcba18` narrowed. `57cdda6c` changed judges
  (`tools/conform`, `tools/check-scope`, `harness/merge-request`), so cycle 42 runs the
  full check whatever the count; it stays every cycle anyway (the failed line of cycle 39
  is among the last eight, PROMPT_AMENDMENTS item 26). Start the full check only when no
  merge of probes can land under it.
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused` with a reason that names the root worktree: run
  `harness/merge-request --json` again in the shard (step 7).
- M3: nineteen areas are merged and API coverage is 100.0% (1399 of 1399). The fuzzer,
  its exclusions, the workflow's areas and the regression cases in the judges are merged:
  the ratchet, the gate and the merge queue run `conformance/regressions/`. Left for the
  completion of M3: the 100,000 cases (`Combine/fuzz-1` to `fuzz-4`), the open narrow
  lines of `## M3`, then `M3/retrospective`.
- `harness/review-findings.jsonl` is over its budget (177 KB of 150): nothing in it meets
  the pruning rule of step 10 until M3 completes and the 153 lines of M2 units go.

## Next three things

1. `Combine/fuzz-1` (`fuzz-loop`, seeds 0 to 9999; the supervisor passes `seedStart`
   and `seedEnd` from the BACKLOG line), alone in the shard first: it is the first run of
   the changed workflow and of the changed generator, then `fuzz-2` to `fuzz-4`. Its
   statuses are in `harness/CYCLE.md` step 7. Known before it runs
   (`docs/known-gaps.md`, Harness): with the cases of several groups in the shard a
   fixer's `make check` fails until every group is fixed; if a run comes back with groups
   lost for that, queue a critical task on `fuzz-loop.js` (groups one at a time).
   A line that changes no memo, declaration or
   implementation cannot pass `area-loop` (it ends `lost` at the spec or the implement
   stage, ADR-0039): the R64 regenerations do change them and run one area per cycle
   (two areas never run together: both edit `api-docs/Combine.json`); the bounding probes
   of `Combine/Timing` are probes only and need the workflow changed or a memo change
   first. A cycle commits its state files as soon as its workflows are launched.
2. M4 may start now. Decompose it under `## M4` (by `docs/api-usage.md`) when M3's areas
   are done or wait on the oracle; its first three units are the trial of section 4.6.
   `Combine/FoundationIntegration`, `Foundation/BlockClasses`, `M4/probe-stage-on-target`
   and `M4/objc4-x86_64` are already there. `tools/next-work` reads only `## M3`.
3. Rework takes at most one slot in three: the four narrow regenerations under R64
   (`Combine/Sink`, `Filtering`, `Protocols`, `Buffering`), the
   bounding probes of `Combine/Timing`, `M2/quarantine-holdout-path`, the three `M1/*`
   tasks. A run cut off by a usage limit is `lost`: resume it with `resumeFromRunId`.
   The task output file of a workflow is JSON with the items under `result`. A Bash
   command that both names a judge output (`STATUS.json`, `PASSING.txt`) and opens or
   writes a file is rejected by the hook, as is a program taken from a variable or a
   substitution: read those with `jq` or `wc` in a command of their own.
   `weakened-check` stands six times in the findings log in six behaviors: a catch-all,
   no `rule-amend` (PROMPT_AMENDMENTS item 22c).

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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

- 2026-11-29 (cycle 40, no stop at a usage limit): two workflow runs, three units merged
  with one reviewer each. The full `make check` passed on `beb4812a`. `Combine/fuzzer`
  (`task-loop`, critical): generator, interpreter, minimizer, batches through the oracle
  queue; 12 findings, 3 must-fix (2 fixed, 1 out of scope: scratch cases left in the
  shard, removed by the supervisor). `Combine/fuzz-0` (`fuzz-loop`, trial, seeds 0 to
  999): 1 diff, the order in which `flatMap` serves held elements, fixed (7 findings,
  none must-fix) and merged by the supervisor after a `refused` (the workflow named the
  module as the gate's area); 15 inputs that end the simulator's host are queued as
  generator exclusions.

- 2026-11-29 (cycle 39, no stop at a usage limit): three workflow runs, two units merged
  with one reviewer each. The full `make check` failed on `9ff9725a` by a collision with
  a merge (ADR-0040) and passed on `84a98ce8`. `Combine/AsyncValues` (`area-loop`, probe
  repair): the probes that read the upstream's `cancel` wait for it, goldens written
  again by the oracle; 6 findings, none must-fix, in `docs/known-gaps.md`.
  `Combine/ErrorHandling` (`area-loop`) was `lost` at the spec stage and became, with the
  line of `Combine/Future`, the task `Combine/compile-probe-names` (ADR-0039,
  `task-loop`, no finding): API coverage of Combine is 100.0%.

- 2026-11-29 (cycle 38, no stop at a usage limit): one workflow run, one unit merged with
  one reviewer (5 findings, 1 must-fix, in probes and so out of the fixer's scope:
  queued first in `BACKLOG.md`). The full `make check` passed on `66d38710`.
  `Combine/AsyncValues` (`area-loop`): 108 public and 28 holdout probes pass, none
  quarantined; `Publisher.values`, `AsyncPublisher`, `AsyncThrowingPublisher`.

- 2026-11-29 (cycle 37, no stop at a usage limit): one workflow run, one unit merged with
  one reviewer (7 findings, none must-fix, none fixed: all in `docs/known-gaps.md`). The
  full `make check` passed on `b004e83d`. `Combine/Buffering` (`area-loop`): 217 public
  and 57 holdout probes pass, none quarantined; `buffer`, `encode`, `decode`, the two
  coder protocols. One probe that ended the simulator's process was deleted: a narrow
  regeneration under R64 is queued; the supervisor cut the crash text from the memo
  (ADR-0035). The Foundation coders' conformances are named under `## M4`.
