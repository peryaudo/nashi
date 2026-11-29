# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-11-29
Last updated: 2026-11-29 (cycle 39)

## In progress

- Cycle 39 merged the probe repair of `Combine/AsyncValues` (`53f2bcbd`). `area-loop` for
  the coverage line of `Combine/ErrorHandling` ended `lost` at the spec stage (nothing for
  the spec author to commit), so that line and the one of `Combine/Future` are now the task
  `Combine/compile-probe-names` (ADR-0039), launched with `task-loop` alone in shard-0. A
  cycle that finds this line reads the item's last line of
  `harness/state/merge-log.jsonl` before it launches the task again.
- The build daemon builds the package with the official toolchain and then every module
  of `Sources/` for `<arch>-nashi-linux-gnu` with Nashi's compilers; the probes still run
  against the first build (ADR-0036; `M4/probe-stage-on-target` is queued under `## M4`).
- The shared toolchain tree is built from main's 23 patches (`toolchain/patches/swift/`,
  Swift 6.4.3). Do not start two jobs of `toolchain/build` during one `make check`. The
  runtime is objc4-951.7 as `libobjc.so.A`, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The judges run by change (`tools/check-scope`). Cycle 38 ran the full check on
  `66d38710`, before the narrowed merge of `Combine/AsyncValues` (`a53ef23f`), which
  the next full run covers: it passed. The last eight
  lines of `harness/full-check.jsonl` do not yet cover the 20 narrowed merges that
  PROMPT_AMENDMENTS item 26 asks for, so the full run stays every cycle (skipped when
  main differs from `harness/state/full-check-pass` only in state files).
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused` with a reason that names the root worktree: run
  `harness/merge-request --json` again in the shard (step 7).
- M3: nineteen areas are merged (6847 Combine probes on the ratchet list, no
  unimplemented trap under `Sources/Combine/`, nothing quarantined).
  `tools/api-coverage Combine` prints 96.0% (1344 of 1399): the 41 entries of
  `Combine/ErrorHandling` and the 14 of `Combine/Future` name no compile probe. Queued:
  the probe repair of `Combine/AsyncValues` (first: six public probes on the ratchet
  list and their holdout copies can fail by a race in the probe), those two narrow
  lines, `Combine/fuzzer`.

## Next three things

1. One Combine area per cycle, the probe repair of `Combine/AsyncValues` first (a probe of
   that area that fails by its race in a merge gate is not a defect of the unit being
   merged: request the merge again; two areas never run together:
   both edit `api-docs/Combine.json`); beside it at most one task whose paths do not
   meet it and that does not change the oracle daemon, the build daemon or the workflows
   the area is using (cycles 34 to 38 ran the area alone for that reason). After
   it, the narrow `Combine/ErrorHandling` and `Combine/Future`
   lines close the coverage; check with `tools/api-coverage Combine --complete`. `Combine/fuzzer` is
   critical and changes the oracle daemon: run it alone. A cycle commits its state files
   as soon as its workflows are launched.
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

- 2026-11-29 (cycle 34, no stop at a usage limit): one workflow run, one unit merged with
  one reviewer (9 findings, 2 must-fix, both fixed before the merge). The full
  `make check` passed on `b64145d2` and on `d04b063e`. `Combine/Connectable` (`area-loop`): 204 public and
  51 holdout probes pass, none quarantined; the fixer broke a retain cycle of `share()`
  and narrowed a trap to the thread inside `connect()`. The supervisor discarded the six
  quarantined Combine probes with `tools/conform --discard`.
