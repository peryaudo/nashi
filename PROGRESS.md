# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-27
Last updated: 2026-11-27 (cycle 27, launched)

## In progress

- Cycle 27 launched in `shard-0`: `area-loop` on `Combine/SequenceOperators` and `task-loop`
  on `M2/libdispatch-notice`, with the full `make check` running on `c26d7313`. If this
  cycle ended without a marker, read `harness/state/merge-log.jsonl` for what merged and
  record it by `harness/CYCLE.md` step 7. `harness/oracle-daemon` does not start by itself for a workflow's
  run job: when `area-loop` returns `waiting-for-oracle` at once, run
  `harness/oracle-request --kind ping`, see that `oracle/queue/` is empty, and launch a
  fresh run (it continues from the probes the earlier run committed). Twice now.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- M2 toolchain: twenty-three patches in `toolchain/patches/swift/` (the triple
  `<arch>-nashi-linux-gnu`; `toolchain/README.md`). `toolchain/build` builds for the target
  the core standard library with ObjC interop and, since `M2/stdlib-overlays` (cycle 26),
  Concurrency, StringProcessing, RegexBuilder, the Glibc overlay, Synchronization and
  Observation; a program links with lld by the triple alone. A program that hands a
  closure to ObjC as a block still needs `-lBlocksRuntime` by hand (`docs/known-gaps.md`):
  tell `M2/root-class` and `M2/bridge-minimal`. Do not start two jobs of `toolchain/build`
  during one `make check`.
- M2 runtime: objc4-951.7 is ported to ELF and glibc as `libobjc.so.A`
  (`ThirdParty/objc4/elf/`), aarch64 only; blocks are objects over the toolchain's
  `libBlocksRuntime.so`. `ThirdParty/objc4/elf/README.md` holds what ADR-0002 will take.
- The judges run by change (`tools/check-scope`). The full `make check` takes 25 minutes on
  main; `harness/full-check.jsonl` holds four lines of the eight that PROMPT_AMENDMENTS
  item 26 asks for (6 narrowed merges of 20). A change of `RULEBOOK.md` gets the full scope.
- M3 beside M2: eight areas are merged (`Combine/Protocols`, `Sink`, `Subjects`, `Published`,
  `Sequence`, `Mapping`, `Filtering`, `Reducing`; 3,175 public Combine probes on the
  ratchet list). Ten `Combine/*` areas are queued under `## M2` in `BACKLOG.md`.

## Next three things

1. A cycle takes one area beside one toolchain task in `shard-0` and commits its state
   files as soon as they are launched. Next by `tools/next-work`:
   `Combine/SequenceOperators` beside `M2/libdispatch-notice` (critical, small: the notices
   lack the libdispatch that the target's Concurrency needs at run time), then
   `M2/root-class`. Two areas never run together (both edit `api-docs/Combine.json`), nor
   two toolchain tasks.
2. Probes with two subscribers of one subject keep a log per subscriber (R65, ADR-0030).
   `Combine/Mapping` still has two quarantined probes of the old shape: discard them
   (`tools/conform --discard`, section 7.6 step 5) or have a spec author rewrite them under
   R65. `M2/quarantine-holdout-path` (critical) is queued: the oracle daemon writes holdout
   names into the public quarantine list.
3. Rework takes at most one slot in three: the four narrow regenerations under R64
   (`Combine/Sequence`, `Sink`, `Filtering`, `Protocols`; lines with `sendback` at the end
   of the areas), then `M1/implementer-commit-mark`, `M1/r2-exists-status`,
   `M1/judge-hardening`. `rule-amend` ran in cycle 26 and may run from cycle 29 on. A run
   cut off by a usage limit is `lost`: resume it with `resumeFromRunId` after the reset.
   The task output file of a workflow is JSON with the items under `result`. When
   `tools/state-budget` names a file, cut long entries to their main points with a pointer
   to `harness/review-findings.jsonl` (ADR-0025). Not queued yet: the Combine fuzzer
   (section 7.7), the Foundation integration of Combine (after M4), the x86_64 messenger of
   the objc4 port (needs an x86_64 machine).

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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

- 2026-11-27 (cycle 25, about 6.5 hours, no stop at a usage limit): four workflow runs,
  three units merged with one reviewer each (27 findings, 8 must-fix, all fixed). The full
  run is the merge queue's on `f0156ab1` (ADR-0028). `M2/conform-pending-cost` (critical; 6,
  1; left in the queue by cycle 24). `M2/stdlib-objc-interop` (`task-loop`, critical; 10, 2):
  `toolchain/build` builds the core standard library of the target with ObjC interop against
  the ported runtime. `M2/conform-build-memory` (`task-loop`, critical; 11, 5): the probe
  stage is built in parts, a build the memory limit ended is retried and reported as such.
  `Combine/Reducing` ran twice and is not merged: `waiting-for-oracle` (no daemon ran; a
  ping through the gateway started one), then a sendback by a build the 8 GiB limit killed
  (ADR-0029, not counted). Supervisor: cycle 24's state recovered and committed, ADR-0028
  and ADR-0029, open findings in `docs/known-gaps.md`.

- 2026-11-27 (cycle 24, 12 hours, ended by the bound of `harness/supervisor` without a marker;
  recorded by cycle 25): seven workflow runs, five units merged with one reviewer each (31
  findings, 8 must-fix, all fixed or queued). The full `make check` passed on main before the
  cycle. `Combine/Filtering` (`area-loop`; 5, 0): 426 public and 109 holdout probes, all
  public pass. `M2/objc-metadata-elf` (`task-loop`, critical; 6, 2): patches 0006 to 0008,
  clang and swiftc emit Apple-format ObjC metadata into ELF sections the runtime scans, the
  driver links `objcrt.o` and `-lobjc`. `M2/clang-objc-default` (critical; 8, 3): the kept
  clang takes the Apple runtime and the link inputs from a configuration file per triple.
  `M2/conform-filtered-build` (critical; 6, 2): a filtered `tools/conform` builds only the
  probes under the filter. `M2/conform-pending-cost` (critical; 6, 1; merged at the start of
  cycle 25, ADR-0028): entries of the list of non-compiling probes stand while what their
  probe reaches is unchanged, the others are built apart. `Combine/Reducing` was sent back by
  the judge's own time bound and is not counted (ADR-0027).
