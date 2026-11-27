# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-26
Last updated: 2026-11-26 (cycle 23)

## In progress

- No workflow is running. `shard-0` holds no unmerged unit. The 20 target-app clones (1.9 GB,
  gitignored) exist only under `shard-0/apps/`.
- M2 toolchain: the patched compiler is built with five patches in `toolchain/patches/swift/`
  (the triple `<arch>-nashi-linux-gnu`; `toolchain/README.md`, "What the target is held to").
  No standard library for the target yet; a non-resilient module made for the unversioned
  triple is refused by client triples below 26.2 (noted on `M2/stdlib-objc-interop`). Do not
  start two jobs of `toolchain/build` during one `make check`.
- M2 runtime: objc4-951.7 is ported to ELF and glibc as `libobjc.so.A`
  (`ThirdParty/objc4/elf/`, built by `elf/build` with the pinned clang, tests in
  `toolchain/tests/test_objc4.py`), aarch64 only. Blocks are objects over the toolchain's
  `libBlocksRuntime.so`. `ThirdParty/objc4/elf/README.md` holds what ADR-0002 will take from
  both (the first means of section 6.1, no switch under 6.2; BlocksRuntime over libclosure).
  The link line (`objcrt.o`, `-fobjc-runtime=ios-26.2`) is still given by hand.
- The judges run by change (`tools/check-scope`); a unit that touches `ThirdParty/objc4/elf/`
  is judged by the full run (30 min). `make check` on main passed at the start of cycle 23.
- M3 beside M2: six areas are merged (`Combine/Protocols`, `Sink`, `Subjects`, `Published`,
  `Sequence`, `Mapping`; 2,033 public Combine probes on the ratchet list, 8,269 lines in
  all). Twelve `Combine/*` areas are queued under `## M2` in `BACKLOG.md`; the toolchain items
  stand between them, one after each area, so that one runs beside each area.

## Next three things

1. Cycle 24 takes what `tools/next-work` prints: `Combine/Filtering` (`area-loop`) beside
   `M2/objc-metadata-elf` (`task-loop`, critical), then `Combine/Reducing` beside
   `M2/stdlib-objc-interop`. One area and one toolchain task ran side by side in `shard-0`
   twice in cycle 23 and all four merged, at this cost: the task fixer's own `make check` in
   the shard fails in the probe staging directory while the area's `tools/conform` runs
   there, so only the merge queue judges the task's Swift suites. Two areas never run
   together (both edit `api-docs/Combine.json`), nor two toolchain tasks (shared paths).
2. `Combine/Mapping` left two probes quarantined (`scan_state_per_subscriber`,
   `try_scan_state_per_subscriber`); the cause is in the probes (one log shared by two
   subscribers). Either discard them (`tools/conform --discard`, section 7.6 step 5) or have
   a spec author rewrite them with a log per subscriber; until then no golden shows a late
   second subscriber of `scan`. `Foundation/BlockClasses` (queued after `M2/bridge-minimal`)
   gives the three block classes their observed names.
3. Rework takes at most one slot in three and none ran in cycles 21 to 23:
   `M1/implementer-commit-mark`, `M1/r2-exists-status`, `M1/judge-hardening`. `rule-amend`
   ran in cycle 23 (`silent-stub` and `weakened-check` at five) and found no rule to add; not
   again before cycle 26 (PROMPT_AMENDMENTS item 22(c)). An area took 3 h 15 min to 3 h 40 min
   in cycle 23. An `area-loop` run that returns `waiting-for-oracle` leaves its job in
   `oracle/queue/`: wait until the daemon has emptied the queue, then launch a fresh run. A
   run cut off by a usage limit is `lost`: resume it with `resumeFromRunId` after the reset.
   Reading a workflow result: the task output file is JSON with the items under `result`; a
   shell command that names a judge output file together with a write or a pipe into an
   interpreter is rejected by the hook, so read those files in a command of their own. When
   `tools/state-budget` names `docs/known-gaps.md`, a long entry of open findings is cut to
   its main points with a pointer to the unit's lines in `harness/review-findings.jsonl`
   (ADR-0025). Not queued yet: the Combine fuzzer (section 7.7), the Foundation integration
   of Combine (after M4), the x86_64 messenger of the objc4 port (needs an x86_64 machine).

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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

- 2026-11-26 (cycle 22, about 5.5 hours, no stop at a usage limit): two workflow runs, three
  units merged with one reviewer each (25 findings, 9 must-fix, all fixed). The full
  `make check` passed on main before the cycle. `M3/subjects-memo` (`task-loop`; 12, 4): the
  Subjects memo states the oracle's answers and names the unobserved choices.
  `M2/target-availability` (`task-loop`, critical; 7, 1): patches 0004 and 0005, iOS
  availability with the deployment version an iOS triple of the same version gives, and
  `targetEnvironment(simulator)`; the compiler was rebuilt. `Combine/Published` (`area-loop`;
  6, 4): `@Published`, `Published.Publisher`, `assign(to:)`, `ObservableObject`,
  `ObservableObjectPublisher`; 147 public and 37 holdout probes, 184 goldens, all public
  probes pass through the ordinary gate, in 2 h 16 min. Supervisor: ADR-0026, open findings
  listed in `docs/known-gaps.md`.

- 2026-11-26 (cycle 21, about 5 hours, no stop at a usage limit): two workflow runs, two units
  merged with one reviewer each (16 findings, 2 must-fix, both fixed). `M2/judges-by-change`
  (`task-loop`, critical; 9, 2): `tools/check-scope` decides from a unit's paths what
  `make check` and the merge queue run; the two must-fix findings (probes of another module
  that import a changed one, the verification of the judges skipped in a narrowed run) were
  fixed by running and verifying every probe in the narrowed ratchet; judged by the full run.
  `Combine/Subjects` (`area-loop`; 7, 0): `Subject`, `PassthroughSubject`,
  `CurrentValueSubject`, `AnyPublisher`; 227 public and 57 holdout probes, 284 goldens, all
  public probes pass through the ordinary gate, in 1 h 48 min. `make check` passed on main
  before the cycle (30 min). Supervisor: R62 and R63 added from the trial findings, the M3
  rollout queued, open findings listed in `docs/known-gaps.md`.
