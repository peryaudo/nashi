# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-28
Last updated: 2026-11-28 (cycle 32)

## In progress

- Cycle 32 launched `task-loop` on `M2/build-with-nashi-toolchain` in `shard-0`, alone
  (run `wf_7411f02e-838`), and the full `make check` on `fbb9ab6e`. If no result of
  either is recorded below, they were cut off: check `harness/state/merge-log.jsonl` and
  the shard for commits with `Item: M2/build-with-nashi-toolchain` before launching again.
- `M2/bridge-private-selectors` is closed without running (PROMPT_AMENDMENTS item 28,
  ADR-0034): the four members known from swiftlang/swift stay. The shared toolchain tree
  is built from main's 23 patches (rebuilt in cycle 29).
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
- The judges run by change (`tools/check-scope`). The full `make check` of cycle 31
  passed on `2ce52248`; the last eight full runs cover 8 narrowed merges of the 20 that
  PROMPT_AMENDMENTS item 26 asks for, so the full run stays every cycle. Three units
  merged after it under narrowed scopes: cycle 32 runs it (three narrowed merges).
- M3 beside M2: twelve areas are merged (5,784 public Combine probes on the ratchet
  list). Five `Combine/*` areas are queued, `Combine/Timing` first.

## Next three things

1. Complete M2. Launch `M2/build-with-nashi-toolchain` by hand, alone (it changes the
   build daemon, so no area runs beside it); when it has merged, write ADR-0002 and the
   completion record, and do step 9 of `harness/CYCLE.md` with a full `make check`. If it
   is sent back, M2 is completed all the same (it is not a completion condition of
   section 9.1) and the item moves under `## M3`. Otherwise one Combine area per cycle.
   Two areas never run together (both edit `api-docs/Combine.json`), nor two toolchain
   tasks. A cycle commits its state files as soon as its workflows are launched.
2. Quarantined probes of an old shape: two of `Combine/Mapping`, three of
   `Combine/SequenceOperators`, one of `Combine/Combining`
   (`combine_latest_same_subject`). Discard them (`tools/conform --discard`, section 7.6
   step 5) or have a probe author rewrite them. `M2/quarantine-holdout-path` is queued.
3. Rework takes at most one slot in three: the four narrow regenerations under R64, then
   `M1/implementer-commit-mark`, `M1/r2-exists-status`, `M1/judge-hardening`. `rule-amend`
   was not due in cycle 29 (every kind at five or more had a rule; those lines are pruned). A run cut off by a usage
   limit is `lost`: resume it with `resumeFromRunId`. An `oracle-refused` of status 4
   whose detail is a `File exists` of the simulator's launch console went away by
   launching the area again (cycle 31). The task output file of a workflow
   is JSON with the items under `result`. When `tools/state-budget` names a file, cut long
   entries to their main points (ADR-0025). Not queued yet: the Combine fuzzer, the
   Foundation integration of Combine (after M4), the x86_64 messenger of the objc4 port.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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

- 2026-11-28 (cycle 27, no stop at a usage limit): four workflow runs, three units merged
  with one reviewer each (23 findings, 4 must-fix, all fixed before the merge). The full
  `make check` passed on `c26d7313`. `Combine/SequenceOperators` (`area-loop`; 5, 1): 962
  public probes pass, three quarantined. `M2/libdispatch-notice` (`task-loop`, critical; 5,
  0): ADR-0031 and the notices of the libdispatch a Nashi process loads. `M2/root-class`
  (`task-loop`, critical; 13, 3): the module `ObjectiveC` and the root class of Foundation
  on the ported runtime, for acceptance tests 1 and 2. `Combine/Combining` came back
  `waiting-for-oracle` (not counted). Queued: `M2/oracle-daemon-start`,
  `M2/objc-headers-provenance`.
