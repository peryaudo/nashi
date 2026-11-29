# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-11-28
Last updated: 2026-11-28 (cycle 33)

## In progress

- Nothing is in flight. Cycle 33 merged `Combine/Timing` and `M3/coverage-audit`;
  `shard-0` is level with main.
- The build daemon builds the package with the official toolchain and then every module
  of `Sources/` for `<arch>-nashi-linux-gnu` with Nashi's compilers; the probes still run
  against the first build (ADR-0036; `M4/probe-stage-on-target` is queued under `## M4`).
- The shared toolchain tree is built from main's 23 patches (`toolchain/patches/swift/`,
  Swift 6.4.3). Do not start two jobs of `toolchain/build` during one `make check`. The
  runtime is objc4-951.7 as `libobjc.so.A`, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The judges run by change (`tools/check-scope`). The full run of cycle 33 passed on
  `c9131cfa`; the last eight lines of `harness/full-check.jsonl` cover 8 narrowed
  merges of the 20 that PROMPT_AMENDMENTS item 26 asks for, so the full run stays every
  cycle.
- Another session of the human committed `345c3271` (`harness/long-run`, agents keep a
  tool call under four minutes) straight to main during cycle 33. A commit on main while
  the merge queue judges makes its fast-forward fail and the unit comes back `refused`
  with a reason that names the root worktree: run `harness/merge-request --json` again
  in the shard (step 7), as was done for `Combine/Timing`.
- M3: fourteen areas are merged (6,012 public Combine probes on the ratchet list, no
  unimplemented trap under `Sources/Combine/`). `tools/api-coverage Combine` prints
  96.7% (1207 of 1248): the 41 entries of `Combine/ErrorHandling` name no compile probe.
  Six areas are queued, `Combine/Connectable` first, then `Combine/fuzzer`.

## Next three things

1. One Combine area per cycle, `Combine/Connectable` first (two areas never run
   together: both edit `api-docs/Combine.json`); beside it at most one task whose paths
   do not meet it. After `Future`, `Debugging`, `Buffering` and `AsyncValues`, the narrow
   `Combine/ErrorHandling` line closes the coverage; check with `tools/api-coverage
   Combine --complete`. `Combine/fuzzer` is critical and changes the oracle daemon: run
   it alone. A cycle commits its state files as soon as its workflows are launched.
2. M4 may start now. Decompose it under `## M4` (by `docs/api-usage.md`) when M3's areas
   are done or wait on the oracle; its first three units are the trial of section 4.6.
   `Combine/FoundationIntegration`, `Foundation/BlockClasses`, `M4/probe-stage-on-target`
   and `M4/objc4-x86_64` are already there. `tools/next-work` reads only `## M3`.
3. Quarantined probes of an old shape: two of `Combine/Mapping`, three of
   `Combine/SequenceOperators`, one of `Combine/Combining`. Discard them
   (`tools/conform --discard`, section 7.6 step 5) or have a probe author rewrite them;
   M3 asks for a 100% pass rate. Rework takes at most one slot in three: the four narrow
   regenerations under R64, the bounding probes of `Combine/Timing`,
   `M2/quarantine-holdout-path`, the three `M1/*` tasks. A run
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
- 2026-11-28 (cycle 33, no stop at a usage limit): two workflow runs, two units merged
  with one reviewer each (17 findings, 4 must-fix: three fixed before the merge, one out
  of scope and queued). The full `make check` passed on `c9131cfa`. `Combine/Timing`
  (`area-loop`; 6, 2): 228 public probes pass; first `refused` because main moved under
  the merge queue, merged on the second request. `M3/coverage-audit` (`task-loop`,
  critical; 11, 2): `tools/api-coverage`. Queued: `Combine/AsyncValues`, the compile
  probes of `Combine/ErrorHandling`, the bounding probes of `timeout`.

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
