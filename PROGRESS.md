# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-11-28
Last updated: 2026-11-28 (cycle 33)

## In progress

- Cycle 33 launched two runs in `shard-0`: `area-loop` on `Combine/Timing` (run
  `wf_9faa38d4-809`) and `task-loop` on `M3/coverage-audit` (run `wf_92a73ec9-d8a`,
  critical). If this line is still here when a cycle starts, neither result was recorded:
  read `harness/state/merge-log.jsonl` and the shard before launching either again.
- The build daemon builds the package with the official toolchain and then every module
  of `Sources/` for `<arch>-nashi-linux-gnu` with Nashi's compilers; the probes still run
  against the first build (ADR-0036; `M4/probe-stage-on-target` is queued under `## M4`).
- The shared toolchain tree is built from main's 23 patches (`toolchain/patches/swift/`,
  Swift 6.4.3). Do not start two jobs of `toolchain/build` during one `make check`. The
  runtime is objc4-951.7 as `libobjc.so.A`, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The judges run by change (`tools/check-scope`). Two full runs passed in cycle 32, on
  `fbb9ab6e` (three narrowed merges) and the merge queue's on `6bb74dd4`; the last eight
  lines of `harness/full-check.jsonl` cover 8 narrowed merges of the 20 that
  PROMPT_AMENDMENTS item 26 asks for, so the full run stays every cycle.
- M3: thirteen areas are merged (5,784 public Combine probes on the ratchet list, no
  unimplemented trap under `Sources/Combine/`). Five areas are queued, `Combine/Timing`
  first, then `M3/coverage-audit` and `Combine/fuzzer`.

## Next three things

1. One Combine area per cycle, `Combine/Timing` first (two areas never run together:
   both edit `api-docs/Combine.json`); beside it at most one task whose paths do not
   meet it. `M3/coverage-audit` says which symbols still lack probes; queue the areas it
   names. `Combine/fuzzer` is critical and changes the oracle daemon: run it alone. A
   cycle commits its state files as soon as its workflows are launched.
2. M4 may start now. Decompose it under `## M4` (by `docs/api-usage.md`) when M3's areas
   are done or wait on the oracle; its first three units are the trial of section 4.6.
   `Combine/FoundationIntegration`, `Foundation/BlockClasses`, `M4/probe-stage-on-target`
   and `M4/objc4-x86_64` are already there. `tools/next-work` reads only `## M3`.
3. Quarantined probes of an old shape: two of `Combine/Mapping`, three of
   `Combine/SequenceOperators`, one of `Combine/Combining`. Discard them
   (`tools/conform --discard`, section 7.6 step 5) or have a probe author rewrite them;
   M3 asks for a 100% pass rate. Rework takes at most one slot in three: the four narrow
   regenerations under R64, `M2/quarantine-holdout-path`, the three `M1/*` tasks. A run
   cut off by a usage limit is `lost`: resume it with `resumeFromRunId`. The task output
   file of a workflow is JSON with the items under `result`. A Bash command that both
   names a judge output (`STATUS.json`, `PASSING.txt`) and opens or writes a file is
   rejected by the hook: read those with `jq` or `wc` in a command of their own.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
- 2026-11-28 (cycle 32, no stop at a usage limit): one workflow run, one unit merged with
  one reviewer (10 findings, 2 must-fix: one fixed, one answered by ADR-0036). M2 is
  complete (ADR-0002, ADR-0037). The full `make check` passed on `fbb9ab6e` and, in the
  merge queue, on `6bb74dd4`. `M2/build-with-nashi-toolchain` (`task-loop`, critical):
  the build daemon builds every module of `Sources/` for the target as a second step.
  BACKLOG is now `## M3` and `## M4`; no newer runtime, Swift release or model.

- 2026-11-28 (cycle 31, no stop at a usage limit): four workflow runs, three units merged
  with one reviewer each (25 findings, 2 must-fix, both fixed before the merge), one
  `oracle-refused` (status 4, not counted). The full `make check` passed on `2ce52248`.
  `Combine/ErrorHandling` (`area-loop`, second run; 9, 1): 300 public probes pass;
  ADR-0035 and R66 keep the text of a crash of Apple's code out of memos.
  `M2/patch-rebase` (`task-loop`, critical; 11, 1): acceptance test 6.
  `Combine/Schedulers` (5, 0): 262 public probes pass, none quarantined. Tests 1 to 5
  passed in one run of the acceptance runner on `c66ee185`.

- 2026-11-28 (cycle 30, no stop at a usage limit): three workflow runs, two units merged
  with one reviewer each (14 findings, 2 must-fix, both fixed before the merge), one
  sendback. `M2/uikit-importable` (`task-loop`, critical; 6, 1): an empty `UIKit` module,
  acceptance test 4; the merge queue's run was full and passed on `04bf1728`.
  `M2/combine-test-piece` (critical; 8, 1): acceptance test 5 with Nashi's toolchain.
  `Combine/ErrorHandling`: sendback (counted; 343 of 344 public probes, 5 findings).

- 2026-11-28 (cycle 29, no stop at a usage limit): three workflow runs, two units merged
  with one reviewer each (17 findings, 2 must-fix, both fixed before the merge), one run
  stopped. `Combine/Flattening` (`area-loop`, second run; 7, 1): 242 public probes pass,
  none quarantined. `M2/objc-headers-paraphrase` (`task-loop`, critical; 10, 1): the four
  header constructs are written from their pages, `OBJC_ENUM` gives C++ and Objective-C++
  one type; the merge queue's run was full and passed on `1daec88a`. The human answered
  ADR-0033 during the cycle (PROMPT_AMENDMENTS item 28): `M2/bridge-private-selectors`
  was stopped and closed without running (ADR-0034), and the toolchain rebuilt.

- 2026-11-28 (cycle 28, no stop at a usage limit): four workflow runs, four units merged
  with one reviewer each (37 findings, 6 must-fix, all fixed before the merge), one
  sendback. The full `make check` passed on `aa8eacfd`. `Combine/Combining` (`area-loop`;
  6, 1): 843 public probes pass, one quarantined. `M2/oracle-daemon-start` (`task-loop`,
  critical; 12, 1). `M2/objc-headers-provenance` (critical; 10, 2; ADR-0032).
  `M2/bridge-minimal` (critical; 9, 2): acceptance test 3. `Combine/Flattening`: sendback
  (counted). Queued: `M2/bridge-private-selectors` (ADR-0033),
  `M2/objc-headers-paraphrase`.
