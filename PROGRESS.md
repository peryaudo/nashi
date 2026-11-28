# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-28
Last updated: 2026-11-28 (cycle 28)

## In progress

- Cycle 28 launched (2026-11-28): `area-loop` on `Combine/Combining` (run
  `wf_c6d7ff40-879`; it continues from the memo and 1,055 probes of `47a0f4b4` in
  `shard-0`, whose goldens the oracle daemon has written, uncommitted, in the shard) and
  `task-loop` on `M2/oracle-daemon-start` and `M2/objc-headers-provenance` (run
  `wf_5ab2ae64-0da`). The full `make check` runs on `aa8eacfd`. If this cycle died: the
  runs are lost with their session; look at `git -C .worktrees/shard-0 log main..HEAD`
  and `harness/state/merge-log.jsonl` for what was committed or merged, and launch the
  open items again. `M2/bridge-minimal` waits for `M2/objc-headers-provenance` (it builds
  on those headers, in the same worktree).
- Until `M2/oracle-daemon-start` merges: run `harness/oracle-request --kind ping` right
  before each `area-loop` launch and again when its probes stage returns (the daemon exits
  after 30 idle minutes; three area runs were lost to this). The ping may not return
  while a run job is ahead of it in the queue: bound it with `timeout`.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- M2 toolchain: twenty-three patches in `toolchain/patches/swift/` (the triple
  `<arch>-nashi-linux-gnu`; `toolchain/README.md`). `toolchain/build` builds for the target
  the core standard library with ObjC interop and, since `M2/stdlib-overlays` (cycle 26),
  Concurrency, StringProcessing, RegexBuilder, the Glibc overlay, Synchronization and
  Observation; a program links with lld by the triple alone. A program that hands a
  closure to ObjC as a block still needs `-lBlocksRuntime` by hand (`docs/known-gaps.md`):
  tell `M2/root-class` and `M2/bridge-minimal`. Do not start two jobs of `toolchain/build`
  during one `make check`.
- M2 frameworks: `M2/root-class` (cycle 27) added the module `ObjectiveC`
  (`Sources/ObjCRuntime/`, its own library `libswiftObjectiveC.so`, built by
  `Sources/ObjCRuntime/build-frameworks`) and the root class, protocol and autorelease
  pool of Foundation; `description` and `debugDescription` trap until the bridge exists.
- M2 runtime: objc4-951.7 is ported to ELF and glibc as `libobjc.so.A`
  (`ThirdParty/objc4/elf/`), aarch64 only; blocks are objects over the toolchain's
  `libBlocksRuntime.so`. `ThirdParty/objc4/elf/README.md` holds what ADR-0002 will take.
- The judges run by change (`tools/check-scope`). The full `make check` takes 25 minutes on
  main; `harness/full-check.jsonl` holds four lines of the eight that PROMPT_AMENDMENTS
  item 26 asks for (8 narrowed merges of 20). The last line is of `c26d7313`; main has
  since taken `Combine/SequenceOperators` and `M2/libdispatch-notice` (narrowed) and
  `M2/root-class` (judged by the merge queue under scope `full` on `90445dbc`, which the
  supervisor did not write down as a full run of its own): cycle 28 runs the full check. A change of `RULEBOOK.md` gets the full scope.
- M3 beside M2: eight areas are merged (`Combine/Protocols`, `Sink`, `Subjects`, `Published`,
  `Sequence`, `Mapping`, `Filtering`, `Reducing`; 3,175 public Combine probes on the
  ratchet list). Ten `Combine/*` areas are queued under `## M2` in `BACKLOG.md`.

## Next three things

1. `tools/next-work` gives `M2/oracle-daemon-start` (critical, asked for by the overseeing
   session) first: run it beside `Combine/Combining` (ping first). Then
   `M2/objc-headers-provenance` (critical: headers of the ObjectiveC module under
   Apache-2.0 that read like objc4's text; section 2.2 item 4) and `M2/bridge-minimal`
   (acceptance test 3; tell it that a closure handed to ObjC as a block needs
   `-lBlocksRuntime` by hand). Two areas never run together (both edit
   `api-docs/Combine.json`), nor two toolchain tasks. A cycle commits its state files as
   soon as its workflows are launched.
2. Quarantined probes of an old shape: two of `Combine/Mapping` and three of
   `Combine/SequenceOperators` (`prefix_until_output_*_identity`, a text that differs per
   run beside the booleans). Discard them (`tools/conform --discard`, section 7.6 step 5)
   or have a probe author rewrite them. `M2/quarantine-holdout-path` (critical) is queued.
3. Rework takes at most one slot in three: the four narrow regenerations under R64
   (`Combine/Sequence`, `Sink`, `Filtering`, `Protocols`), then
   `M1/implementer-commit-mark`, `M1/r2-exists-status`, `M1/judge-hardening`. `rule-amend`
   ran in cycle 26 and may run from cycle 29 on. A run cut off by a usage limit is `lost`:
   resume it with `resumeFromRunId` after the reset. The task output file of a workflow is
   JSON with the items under `result`. When `tools/state-budget` names a file, cut long
   entries to their main points (ADR-0025). Not queued yet: the Combine fuzzer (section
   7.7), the Foundation integration of Combine (after M4), the x86_64 messenger of the
   objc4 port and of the forwarding trampoline (needs an x86_64 machine).

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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
