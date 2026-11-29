# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-11-29
Last updated: 2026-11-29 (cycle 40)

## In progress

- Cycle 40 merged `Combine/fuzzer` (`32acc5a5`, judged at scope full) and launched
  `fuzz-loop` for the trial `Combine/fuzz-0`, seeds 0 to 999, in shard-0 (run
  `wf_35ade116-fc9`): the first run of the fuzzer against the Mac. A cycle that finds
  this line reads `harness/state/merge-log.jsonl` and the shard's log first.
- The build daemon builds the package with the official toolchain and then every module
  of `Sources/` for `<arch>-nashi-linux-gnu` with Nashi's compilers; the probes still run
  against the first build (ADR-0036; `M4/probe-stage-on-target` is queued under `## M4`).
- The shared toolchain tree is built from main's 23 patches (`toolchain/patches/swift/`,
  Swift 6.4.3). Do not start two jobs of `toolchain/build` during one `make check`. The
  runtime is objc4-951.7 as `libobjc.so.A`, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The judges run by change (`tools/check-scope`). Cycle 39 ran the full check twice: the
  run on `9ff9725a` failed its ratchet only by a collision with the merge of
  `Combine/AsyncValues` under it (ADR-0040), the run on `84a98ce8` passed. The narrowed
  merge of `Combine/compile-probe-names` (`fa2a32fd`) came after it, which the next full
  run covers. The failed line breaks the eight passes PROMPT_AMENDMENTS item 26 asks
  for, so the full run stays every cycle (skipped when main differs from
  `harness/state/full-check-pass` only in state files). Start the full check only when
  no merge of probes can land under it, or run it again after the merge.
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused` with a reason that names the root worktree: run
  `harness/merge-request --json` again in the shard (step 7).
- M3: nineteen areas are merged (the Combine probes on the ratchet list all pass, no
  unimplemented trap under `Sources/Combine/`, nothing quarantined).
  `tools/api-coverage Combine --complete` exits 0: 100.0% (1399 of 1399). Left for the
  completion of M3: `Combine/fuzzer` and its 100,000 cases, the open narrow lines of
  `## M3`, then `M3/retrospective`.

## Next three things

1. `Combine/fuzzer` (`task-loop`, critical, changes the oracle daemon): run it alone,
   then the 100,000 cases as `fuzz` items. A line that changes no memo, declaration or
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

- 2026-11-29 (cycle 35, no stop at a usage limit): two workflow runs, one unit merged with
  one reviewer (7 findings). The full `make check` passed on `bac22a72`. `Combine/Future`
  (`area-loop`): first `oracle-refused` (status 4, not counted; ADR-0038), merged on the
  second run. Queued: the compile-probe names of the area's 14 api-docs entries.
