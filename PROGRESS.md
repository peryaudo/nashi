# PROGRESS

Current milestone: M2 (toolchain and ObjC runtime)
Completed milestones: M0, M1
Last preflight: 2026-11-26
Last updated: 2026-11-26 (cycle 22)

## In progress

- No workflow is running. `shard-0` holds no unmerged unit. The 20 target-app clones (1.9 GB,
  gitignored) exist only under `shard-0/apps/`.
- M2: the patched compiler is built with five patches in `toolchain/patches/swift/` (the triple
  `<arch>-nashi-linux-gnu`: platform name `nashi`, `os(iOS)` true, ObjC interop on by default,
  availability platform iOS with the deployment version from the triple or the pinned 26.2,
  `targetEnvironment(simulator)` true). `toolchain/build` applies them to a copy
  `$NASHI_TOOLCHAIN_DIR/swift-nashi` and keeps the last good compiler
  (`~/.cache/nashi-toolchain`, record `build/nashi-built.json`, kept copy 3). No standard
  library for the target yet; when it is built, a non-resilient module made for the unversioned
  triple is refused by client triples below 26.2 (noted on `M2/stdlib-objc-interop`). Do not
  start two jobs of `toolchain/build` during one `make check`. What ADR-0002 will take from
  the target is in `toolchain/README.md` ("What the target is held to").
- The judges run by change (`tools/check-scope`); `make check` on main is always the full run
  (30 min) and passed at the start of cycle 22, the first full run after a narrowed merge.
- M3 beside M2: four areas are merged (`Combine/Protocols`, `Combine/Sink`,
  `Combine/Subjects`, `Combine/Published`; 7,221 lines on the ratchet list). Fourteen
  `Combine/*` areas are queued under `## M2` in `BACKLOG.md`, with the toolchain items between
  them. ADR-0026: a member without a documentation page is declared only when the official
  compiler requires it for a documented declaration (the two of `Published`).

## Next three things

1. Cycle 23 takes what `tools/next-work` prints: `Combine/Sequence`, `Combine/Mapping`
   (`area-loop`, ordinary gate), `M2/objc4-elf` (`task-loop`, critical). The two areas both
   edit `api-docs/Combine.json` in one shard: one after the other, each in its own run (an
   area took 2 h 16 min in cycle 22). Two units of one shard must not run `make check` there
   at once.
2. Then `Combine/Filtering`, `Combine/Reducing`, `M2/blocks-runtime` in the order of the
   backlog (toolchain items share `toolchain/patches/**`, `toolchain/tests/**`,
   `ThirdParty/**`: one at a time). An `area-loop` run that returns `waiting-for-oracle` leaves
   its job in `oracle/queue/`: wait until the daemon has emptied the queue, then launch a fresh
   run (a resume replays the cached answer). A run cut off by a usage limit is `lost`: resume
   it with `resumeFromRunId` after the reset.
3. Rework takes one slot in three and none ran in cycles 21 and 22:
   `M1/implementer-commit-mark`, `M1/r2-exists-status`, `M1/judge-hardening`. Reword license
   markers quoted in findings before appending them to the log. `rule-amend` has not run
   since before cycle 16; only catch-all kinds are over five (PROMPT_AMENDMENTS item 22(c)).
   Reading a workflow result: the task output file is JSON with the items under `result`; a
   shell command that names a judge output file together with a write is rejected by the
   hook, so read those files in a command of their own. When `tools/state-budget` names a
   file that the criteria of step 10 cannot bring under budget, ADR-0025 says what else may
   go. The Combine fuzzer (section 7.7) and the Foundation integration of Combine (after M4
   gives Foundation a target) are not queued yet.

## How to resume

Inside tmux, from the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop cleanly, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Recently completed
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

- 2026-11-26 (cycle 20, about 6.5 hours, no stop at a usage limit): three workflow runs, three
  units merged with one reviewer each (23 findings, 1 must-fix, fixed).
  `M2/check-during-build` (`task-loop`; 10, 1): a job keeps the last good compiler and its
  record usable until the new build has ended with status 0. `M2/acceptance-in-check`
  (`task-loop`; 6, 0): `make check` runs the acceptance runner's tests, and test 5 is really
  built with the official toolchain. `Combine/Sink` (`area-loop`; 7, 0): `Subscribers.Sink`,
  `Subscribers.Assign`, `AnyCancellable`, `Just`, `Empty`, `Fail`; 255 public probes pass
  through the ordinary gate; one probe that ended the oracle process was discarded.
  `make check` passed on main before the cycle and in the merge queue for each unit. On the
  overseeing session's notes: uuid-dev wording corrected, three state files pruned (ADR-0025),
  `M2/judges-by-change` queued and `harness/CYCLE.md` step 7 amended.

- 2026-11-25 (cycle 19, about 9.5 hours, of which about 3 stopped at the Fable usage limit):
  four workflow runs for two units, both merged (18 findings, 3
  must-fix, all fixed). `M2/toolchain-target` (`task-loop`; 9, 2): the Nashi target as three
  patches to `swift` and the patched compiler built; the first run was lost when the fixer hit
  the usage limit, and the resumed run merged. `Combine/Protocols` (`area-loop`; 9, 1): 460
  probes written, 448 goldens, 11 probes that crashed the simulator and 1 quarantined probe
  settled by the author; 356 public probes pass against `Sources/Combine` through the ordinary
  gate; the first run came back `waiting-for-oracle` and a fresh run merged. `make check`
  passed on main before the cycle and after each merge. Queued: `M2/check-during-build`,
  `M2/target-availability`.

- 2026-11-25 (cycle 18, about 5 hours): three `task-loop` runs, three units merged (21 findings,
  6 must-fix, all fixed): `M2/toolchain-build-stock` (swiftc and the standard library of Swift
  6.4.3 built from the pinned checkout in 1 h 22 min), `M2/objc4-license-files`,
  `M3/combine-target`.
