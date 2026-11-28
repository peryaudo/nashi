# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-28
Last updated: 2026-11-28 (cycle 31)

## In progress

- Cycle 31 merged `Combine/ErrorHandling` (second run) and `M2/patch-rebase`, and has
  `area-loop` on `Combine/Schedulers` in flight in `shard-0` (a run id of the launching
  session: if the cycle died, the item is simply queued; look in the shard for commits
  with its trailer before launching it again).
- `M2/bridge-private-selectors` is closed without running (PROMPT_AMENDMENTS item 28,
  ADR-0034): the four members known from swiftlang/swift stay. The shared toolchain tree
  is built from main's 23 patches (rebuilt in cycle 29).
- `M2/oracle-daemon-start` merged: the oracle stage of `area-loop` keeps a daemon alive
  itself, so the supervisor no longer pings. A new result status `oracle-refused` is in
  `harness/CYCLE.md` step 7.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- M2 acceptance tests: all six are met. Tests 1 to 5 passed in one run of
  `toolchain/acceptance/run` with Nashi's toolchain and modules on `c66ee185` (cycle 31:
  `Sources/ObjCRuntime/build-frameworks`, `Sources/UIKit/build-module`, then the runner
  with the flags of the latter's `flags.json`; exit 0, five lines `pass`). Test 6:
  `toolchain/rebase` moves the 23 patches from 6.4.2 to the pinned 6.4.3 (exit 0); what
  that run does not show, and the tracking procedure, are in `docs/known-gaps.md`
  ("Toolchain"). Still owed before the completion record of M2: ADR-0002 (the adopted
  means of realization; `DECISIONS.md` has none yet), `M2/build-with-nashi-toolchain`
  (the plan of cycle 30 puts it first), a full `make check`, and step 9 of the cycle.
- M2 toolchain: twenty-three patches in `toolchain/patches/swift/` (the triple
  `<arch>-nashi-linux-gnu`; `toolchain/README.md`). A program that hands a closure to ObjC
  as a block needs `-lBlocksRuntime` by hand (`docs/known-gaps.md`). Do not start two jobs
  of `toolchain/build` during one `make check`.
- M2 runtime: objc4-951.7 is ported to ELF and glibc as `libobjc.so.A`
  (`ThirdParty/objc4/elf/`), aarch64 only. The module `ObjectiveC` is
  `Sources/ObjCRuntime/` (`build-frameworks`); its headers were rewritten (ADR-0032).
- The judges run by change (`tools/check-scope`). `harness/full-check.jsonl` holds eight
  lines, all passes with nothing missed: the full run stays every cycle
  (PROMPT_AMENDMENTS item 26). The last is the merge queue's full run on `04bf1728`;
  `M2/combine-test-piece` merged after it under a narrowed scope, so cycle 31 runs the
  full `make check` (one narrowed merge to count).
- M3 beside M2: ten areas are merged (`Combine/Flattening` in cycle 29; 5,222 public
  Combine probes on the ratchet list). Seven `Combine/*` areas are queued.

## Next three things

1. `tools/next-work` gives the Combine areas first (`Combine/ErrorHandling` again); take
   one area per cycle beside the M2 tasks, and take the M2 tasks by hand in this order:
   `M2/patch-rebase`, then `M2/build-with-nashi-toolchain`, then the completion of M2. Two areas never run together (both edit `api-docs/Combine.json`),
   nor two toolchain tasks, nor two tasks that build on each other's files in the one
   worktree. A cycle commits its state files as soon as its workflows are launched.
2. Quarantined probes of an old shape: two of `Combine/Mapping`, three of
   `Combine/SequenceOperators`, one of `Combine/Combining`
   (`combine_latest_same_subject`). Discard them (`tools/conform --discard`, section 7.6
   step 5) or have a probe author rewrite them. `M2/quarantine-holdout-path` is queued.
3. Rework takes at most one slot in three: the four narrow regenerations under R64, then
   `M1/implementer-commit-mark`, `M1/r2-exists-status`, `M1/judge-hardening`. `rule-amend`
   was not due in cycle 29 (every kind at five or more had a rule; those lines are pruned). A run cut off by a usage
   limit is `lost`: resume it with `resumeFromRunId`. The task output file of a workflow
   is JSON with the items under `result`. When `tools/state-budget` names a file, cut long
   entries to their main points (ADR-0025). Not queued yet: the Combine fuzzer, the
   Foundation integration of Combine (after M4), the x86_64 messenger of the objc4 port.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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

- 2026-11-28 (cycle 27, no stop at a usage limit): four workflow runs, three units merged
  with one reviewer each (23 findings, 4 must-fix, all fixed before the merge). The full
  `make check` passed on `c26d7313`. `Combine/SequenceOperators` (`area-loop`; 5, 1): 962
  public probes pass, three quarantined. `M2/libdispatch-notice` (`task-loop`, critical; 5,
  0): ADR-0031 and the notices of the libdispatch a Nashi process loads. `M2/root-class`
  (`task-loop`, critical; 13, 3): the module `ObjectiveC` and the root class of Foundation
  on the ported runtime, for acceptance tests 1 and 2. `Combine/Combining` came back
  `waiting-for-oracle` (not counted). Queued: `M2/oracle-daemon-start`,
  `M2/objc-headers-provenance`.

- 2026-11-27 (cycle 26, about 5.5 hours, no stop at a usage limit): five workflow runs,
  three units merged with one reviewer each (22 findings, 6 must-fix: 5 fixed, 1 queued).
  Two full runs of `make check` passed on main (25 minutes each). `Combine/Reducing`
  (`area-loop`): sent back once by a golden of three runs that agreed by chance (counted,
  ADR-0030; the supervisor added R65), `waiting-for-oracle` once, then merged with 716
  public and 180 holdout probes, all public pass, none quarantined. `M2/stdlib-overlays`
  (`task-loop`, critical; 8, 2): the other library modules of the target, the link by lld.
  `rule-amend-26`: R64 (a probe that ends the simulator's process is recorded with a
  precondition and bounded by probes); four narrow regenerations queued. Queued:
  `M2/libdispatch-notice`, `M2/quarantine-holdout-path`.
