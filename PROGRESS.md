# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-11-29
Last updated: 2026-11-29 (cycle 41)

## In progress

- Cycle 41 launched `task-loop` (`Combine/fuzz-exclusions`, `M3/fuzz-loop-area`) and
  `area-loop` (`Combine/Sequence`, the R64 regeneration) in shard-0, and started the full
  check on `887b54da`. A session that finds this line and no result: the items are `lost`
  unless `harness/state/merge-log.jsonl` shows their merges.

- The build daemon builds the package with the official toolchain and then every module
  of `Sources/` for `<arch>-nashi-linux-gnu` with Nashi's compilers; the probes still run
  against the first build (ADR-0036; `M4/probe-stage-on-target` is queued under `## M4`).
- The shared toolchain tree is built from main's 23 patches (`toolchain/patches/swift/`,
  Swift 6.4.3). Do not start two jobs of `toolchain/build` during one `make check`. The
  runtime is objc4-951.7 as `libobjc.so.A`, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The judges run by change (`tools/check-scope`). Cycle 40's full check passed on
  `beb4812a`; the merge queue then judged `32acc5a5` and `b7b4d3b7` (main now) at scope
  full, and `d5d200ec` between them narrowed. The failed line of cycle 39 still breaks
  the eight passes PROMPT_AMENDMENTS item 26 asks for, so the full run stays every cycle
  (skipped when main differs from `harness/state/full-check-pass` only in state files).
  Start the full check only when no merge of probes can land under it.
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused` with a reason that names the root worktree: run
  `harness/merge-request --json` again in the shard (step 7).
- M3: nineteen areas are merged and API coverage is 100.0% (1399 of 1399). The fuzzer
  is merged (`fuzz/Combine/`, `fuzz/minimize/`); its trial of 1000 seeds ran against the
  Mac: 1 diff (fixed, regression case `conformance/regressions/Combine/s234.json`),
  15 cases that end the simulator's host. Left for the completion of M3: the three
  tasks the trial and the review queued, the 100,000 cases, the open narrow lines of
  `## M3`, then `M3/retrospective`.
- `harness/review-findings.jsonl` is over its budget (155 KB of 150): nothing in it meets
  the pruning rule of step 10 until M3 completes and the 153 lines of M2 units go.

## Next three things

1. `Combine/fuzz-exclusions` (`task-loop`, generator: the three inputs that end the
   simulator's host, and the coverage of cancel and completion) and `M3/fuzz-loop-area`
   (`task-loop`, critical, the workflow) touch different files and may run together;
   then `M3/regressions-in-gate`. `Combine/fuzz-1` to `fuzz-4` (seeds 0 to 99999; the
   supervisor passes `seedStart` and `seedEnd` from the BACKLOG line) run only after
   the first two have merged. Until `M3/fuzz-loop-area` merges, a fix of `fuzz-loop`
   comes back `refused` and its regression cases stay unsubmitted in the shard: submit
   the fix with `harness/merge-request --json --item <group id> --reviewers 1 --area
   <Module>/<Area>` and then the cases with `--item <run id>`, as cycle 40 did.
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
3. Rework takes at most one slot in three: the five narrow regenerations under R64
   (`Combine/Buffering` among them since cycle 37), the
   bounding probes of `Combine/Timing`, `M2/quarantine-holdout-path`, the three `M1/*`
   tasks. A run cut off by a usage limit is `lost`: resume it with `resumeFromRunId`.
   The task output file of a workflow is JSON with the items under `result`. A Bash
   command that both names a judge output (`STATUS.json`, `PASSING.txt`) and opens or
   writes a file is rejected by the hook, as is a program taken from a variable or a
   substitution: read those with `jq` or `wc` in a command of their own.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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

- 2026-11-29 (cycle 36, no stop at a usage limit): one workflow run, one unit merged with
  one reviewer (5 findings, none must-fix; the fixer brought the memo up to date). The
  full `make check` passed on `192595c7`. `Combine/Debugging` (`area-loop`): 186 public
  and 42 holdout probes pass, none quarantined; `handleEvents`, `print`, `breakpoint`.
