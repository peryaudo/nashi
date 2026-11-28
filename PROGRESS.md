# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-27
Last updated: 2026-11-27 (cycle 26)

## In progress

- Cycle 26 launched `area-loop` on `Combine/Reducing` (run `wf_25b03587-ba6`) and launches
  `task-loop` on `M2/stdlib-overlays` once its full `make check` has ended; if this cycle
  ends without a record below, read `harness/state/merge-log.jsonl` for what merged.
  `Combine/Reducing`: it was sent back twice
  by faults of the judge (ADR-0027, ADR-0029; not counted, reverted in the shard), both
  fixes are merged, and its 893 goldens are in the oracle cache, so the oracle step takes
  minutes. If a holdout probe of it does not compile, the gate now judges that probe alone.
- `M2/conform-build-memory` (merged at `5ce6b6e9`, scope full) changed the probe judge: the
  probes are built in parts sized from the memory limit of `harness/limited`, and a build
  the limit ended is asked again with fewer jobs and ends with status 6, which is not a
  verdict on a probe (read such a sendback as `lost`). The first full `make check` of cycle
  26 is the first on main after it: note its time and compare with 30 min.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- M2 toolchain: the patched compiler is built with sixteen patches in
  `toolchain/patches/swift/` (the triple `<arch>-nashi-linux-gnu`; `toolchain/README.md`).
  clang and swiftc emit Apple-format ObjC metadata and link `objcrt.o` and `-lobjc`
  themselves. `toolchain/build` builds the core standard library of the target with ObjC
  interop against the ported runtime (`M2/stdlib-objc-interop`, merged in cycle 25); the
  other library modules are queued as `M2/stdlib-overlays`. Do not start two jobs of
  `toolchain/build` during one `make check`.
- M2 runtime: objc4-951.7 is ported to ELF and glibc as `libobjc.so.A`
  (`ThirdParty/objc4/elf/`), aarch64 only; blocks are objects over the toolchain's
  `libBlocksRuntime.so`. `ThirdParty/objc4/elf/README.md` holds what ADR-0002 will take.
- The judges run by change (`tools/check-scope`). The full run of cycle 25 is the merge
  queue's on `f0156ab1` (ADR-0028); `harness/full-check.jsonl` holds two lines of the eight
  that PROMPT_AMENDMENTS item 26 asks for.
- M3 beside M2: seven areas are merged (`Combine/Protocols`, `Sink`, `Subjects`, `Published`,
  `Sequence`, `Mapping`, `Filtering`; 2,459 public Combine probes on the ratchet list).
  Eleven `Combine/*` areas are queued under `## M2` in `BACKLOG.md`.

## Next three things

1. A cycle takes at most two workflow runs (one area beside one toolchain task in `shard-0`)
   and commits its state files as soon as they are launched: cycle 24 took seven runs, met
   the 12-hour bound of `harness/supervisor`, and left its state uncommitted. Next by
   `tools/next-work`: `Combine/Reducing` beside `M2/stdlib-overlays`. Two areas
   never run together (both edit `api-docs/Combine.json`), nor two toolchain tasks.
2. `Combine/Mapping` left two probes quarantined (`scan_state_per_subscriber`,
   `try_scan_state_per_subscriber`); the cause is in the probes (one log shared by two
   subscribers). Either discard them (`tools/conform --discard`, section 7.6 step 5) or have
   a spec author rewrite them with a log per subscriber. `Foundation/BlockClasses` (queued
   after `M2/bridge-minimal`) gives the three block classes their observed names.
3. Rework takes at most one slot in three and none ran in cycles 21 to 25:
   `M1/implementer-commit-mark`, `M1/r2-exists-status`, `M1/judge-hardening`. `rule-amend`
   ran in cycle 23 and may run from cycle 26 on, only for a kind that names one behavior
   (`weakened-check`, `weak-test` and `silent-stub` stand at six or seven; PROMPT_AMENDMENTS
   item 22(c)). An `area-loop` run that returns `waiting-for-oracle` leaves its job in
   `oracle/queue/`: wait until the daemon has emptied the queue, then launch a fresh run. A
   run cut off by a usage limit is `lost`: resume it with `resumeFromRunId` after the reset.
   The task output file of a workflow is JSON with the items under `result`. When
   `tools/state-budget` names `docs/known-gaps.md`, a long entry of open findings is cut to
   its main points with a pointer to the unit's lines in `harness/review-findings.jsonl`
   (ADR-0025). Not queued yet: the Combine fuzzer (section 7.7), the Foundation integration
   of Combine (after M4), the x86_64 messenger of the objc4 port (needs an x86_64 machine).

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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

- 2026-11-26 (cycle 23, about 7.5 hours, no stop at a usage limit): five workflow runs, four
  units merged with one reviewer each (33 findings, 4 must-fix, all fixed or queued). The full
  `make check` passed on main before the cycle. `M2/objc4-elf` (`task-loop`, critical; 12, 1):
  objc4 ported to ELF and glibc as `libobjc.so.A`, aarch64 only, with ObjC tests of classes,
  messaging, forwarding, categories, protocols, weak references, pools, associations.
  `M2/blocks-runtime` (`task-loop`, critical; 10, 2): blocks as objects over the toolchain's
  BlocksRuntime; the block class names are placeholders (`Foundation/BlockClasses` queued).
  `Combine/Sequence` (`area-loop`; 4, 0): 630 public and 158 holdout probes, all public pass.
  `Combine/Mapping` (`area-loop`; 7, 1): 420 public and 106 holdout probes, 418 public pass,
  2 quarantined. `rule-amend-23`: no change. Supervisor: objc4 row of the notices corrected,
  toolchain items interleaved with the areas in the backlog, open findings in
  `docs/known-gaps.md`.
