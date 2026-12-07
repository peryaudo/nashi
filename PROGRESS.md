# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-06
Last updated: 2026-12-06 (after cycle 63: migrated to the x86_64 host; cycle 64 is the first there)

## In progress

- NEW HOST since 2026-12-06 (items 40 and 41, ADR-0060, ADR-0061): x86_64, 32 threads, 62 GiB, Ubuntu 24.04, repository
  at `~/nashi`. Main does NOT build for the target here until `M4/objc4-x86_64` (first line of `## M3`, `task-loop`,
  critical) has merged: the runtime has no x86_64 messenger, so every build of the build daemon ends at
  `Sources/ObjCRuntime/build-frameworks` and `tools/conform` runs no probe. Therefore, until that unit has merged:
  do NOT run step 4's `make check` on main, do NOT launch `burndown` or `compile-fix` for it, write no line to
  `harness/full-check.jsonl`, and launch ONLY that unit, alone in shard-3 (`harness/shards path 3`), nothing else
  (not `Combine/fuzz-8`: its fuzzer does not run without the fork's compilers; not `Foundation/Threading`). Its merge
  is judged by the queue's full `make check`, the first green one on this host. In the cycle in which it has merged, or
  the first after it: run step 4 in full on main, timed by step (lints, each Python suite, the package build and its
  suites, each part's stage, build and run for each toolchain, the fuzzers' self-checks, the regression cases), write
  the figures at the end of the line `M4/probe-run-in-parallel`, and log the line as the first of this host.
- The port unit: the supervising session started `toolchain/build` on 2026-12-06 in the shared tree
  (`~/.cache/nashi-toolchain`, fetched for x86_64); it builds the compilers and ends at the runtime, and the unit
  continues from it (one build at a time; check `toolchain/build --status` first). After its build the measurement of
  ADR-0060 (e) 3 is made in shard-3 (the BACKLOG line says how; the supervisor runs the holdout set); if it names
  probes, the supervisor runs `tools/conform --retract-architecture --holdout --adr 60` in the shard and commits the
  lists under the unit's `Item` trailer. Back to the planner only for ADR-0060 (g).
- Four shards from cycle 64 (`harness/concurrency.json`: 4 shards, 8 agents), one lane each: shard-0 the Foundation
  chain, shard-1 the second Foundation lane (opens only when `M4/lists-merge-by-lines` has merged), shard-2 Combine and
  the fuzzers, shard-3 harness and toolchain tasks. `harness/adjust-concurrency` still rewrites the shards to 1 when it
  changes the agents: restore the 4 after any run that changed it, until `M4/shards-held` has merged. `NASHI_MEM_MAX`
  is not set yet (the default is half the machine for each command): the supervising session sets it in `~/.nashi.env`
  before more than two shards build at once (ADR-0061 (f)).
- Measured on this host on 2026-12-06 beside a toolchain build of 20 jobs, one after another: the lints and Python
  suites of `make lint` that need no compiler all pass and take about 15 minutes, of which `oracle/OracleHost/pytests/
  test_run.py` 315 s, `test_workflow_merge.py` 234 s, `test_merge_request.py` 187 s, `tools/hook-test` 40 s; the oracle
  answers (`tools/preflight` ok, a cached Combine probe through `harness/oracle-request`); the build daemon answers
  and builds the package with the official x86_64 toolchain.
- Why a check holds one core here (the human asked on 2026-12-06; measured on the implementer's run in shard-3): the
  Python suites run one after another and mostly wait (1,045 s of a lint recipe of 1,130 s), the package's suites run
  in one process (569 s), each module for the target is one single-threaded compiler call, and the probes run one at a
  time. Tasks: `M4/probe-run-in-parallel` and `M4/target-build-uses-cores` (new), both after the port and
  `M4/limits-per-shard`. Ubuntu's crash reporter (apport) also takes each crash of a test's child process: at least
  1 s each, 200 calls in the 569 s of the suites. The human turned it off on 2026-12-06 (`sudo systemctl disable --now
  apport.service`): `/proc/sys/kernel/core_pattern` is now `core`, and with the core size limit of 0 no file is
  written. If that file names apport again, the suites that crash a child on purpose run slow.
- M3 is NOT complete (planner, ADR-0058): `Combine/fuzz-8` (fuzz-loop, seeds 0 to 99999, `critical: false`, first
  under `## M3`) must run clean on main, then `M3/retrospective`, then the planner again for the completion record (give
  it the full `make check` result, `tools/api-coverage Combine --complete`, and the §3 rows on runtime, toolchain and
  models); no Combine source may change between the clean run and that record. The four carried M1/M2 tasks are now
  `beside:` lines of `## M4`. `fuzz-8` was stopped with the Linux side near seed 78,000; it committed nothing; relaunch
  it whole (the oracle side is cached), in shard-2, after the port has merged.
- `Foundation/Threading` (area-loop, critical; launched again only after the port has merged and shard-0 is synced
  with main): run 2 and run 3 ended `oracle-refused` (status 4); the causes were
  cleared in shard-0 (`4e78c004`, discard of five quarantined probes; `bd2272c4`, five probes returned to their goldened
  source by ADR-0059). Run 4 was stopped at review; its commits (`dd4a9e23` to `0985b5fb`) stay in shard-0 and the next
  run continues from them. The BACKLOG line says what its probe author must do. Until
  `M4/oracle-quarantines-changed-probe` merges, a probe that has a golden is not edited where its runs may disagree.
- The full check on main is due as the first bullet says (after the port's merge): cycle 63's run was stopped before
  it ended and wrote no line. M3's completion check runs its own after `fuzz-8` and the retrospective.
- Merges now go through `harness/merge-daemon` (item 37, main `e2e3a51e`): workflows return `queued` with a `requestId`;
  read `harness/merge-daemon --result <id>` (exit 3 while none) and record by `harness/CYCLE.md` step 7. No request is
  open at the stop of cycle 63.
- Item 37 (g), cycle 64 still to report (cycle 63 is in `NOTES_FOR_HUMAN.md`): helper tokens (both roles: cache read, new input, output) against
  cycles 56 to 60 (35M, 4.5M, 0.30M) and every result lost to a bad JSON line or a stuck queue; more than one malformed
  helper line over the three cycles puts the helpers back on Opus 5.5 (item 37 (e)). Cycle 62 is the first.
- `Foundation/Threading` ended `judge-failing` in cycle 61 (public 398/401, holdout 91/91): its commits stay in shard-0
  and the next run continues from them; its blocker `M4/dispatch-main-identity` merged (main `1f5370a5`). Shard-0's
  `Locks.swift` (`Date.distantPast`) breaks `FoundationBridgeTests` there: the next Threading run must fix it, and no
  unit on `Sources/Foundation/Bridge/` runs in shard-0 before it. A second `judge-failing` is decided by §3 (planner).
- After an edit of `harness/CYCLE.md` run `python3 harness/tests/test_workflow_merge.py` before the commit.
- Item 34 holds, amended by items 35 to 37: `nashi-reviewer`, `nashi-adjudicator`, `nashi-spec-author` and
  `nashi-planner` run on Fable 5.2, the two helpers on Sonnet 5.5, every other role on Opus 5.5. The supervisor does not
  decide alone a question of §2, a row of §3 that changes a rule, or an ADR that reads a rule in a new way: it asks the
  planner first (item 35 (c)).
- `task-loop` takes `paths` as a JSON array of globs, never a comma-joined string.
- ADR-0057 (the planner) orders the open lines of `## M4`: one Foundation chain top to bottom, `beside:` lines next to
  the chain unit, `short run:` lines only when the cycle has room. It left open whether `UserDefaults`, `FileManager`,
  `Bundle`, `JSONSerialization`, `Timer` and `URLSession` count toward M4's top 95% (a question for the planner).
- A unit restored by revert-of-revert whose original commit no longer applies to main is refused as a conflict: save
  its net diff, `harness/item revert <id>` in the shard, commit the diff once under `<id>-2`, request that.
- `area-loop` on a baseline area can end `lost` at `probe-review` when the probe author reports `fixed` below the
  findings it answered: launch it again; the commits stay in the shard.
- The target has the module `Dispatch`; `Foundation` does not re-export it yet (that is `Foundation/Threading`'s).
  `conformance/TARGET_AREAS.txt` lists `Foundation/RunLoop`, `NSNumber`, `NSError` and `NSString`. The carrier tasks and
  every Foundation area touch `api-docs/Foundation.json`: never beside one another in one worktree, and across shards
  only as ADR-0061 (c) allows. An implementing unit adds its own
  line; its merge is judged by the queue's full `make check` (about 75 minutes on the old host); it is launched `critical: true` when it
  reaches `Sources/Foundation/Bridge/`. Before it is launched, read which types of other areas its public probes name
  (ADR-0050 (e)).
- `Foundation/NotificationCenter` was sent back once (ADR-0050) and waits for NSString, Threading and NSCoding on the
  target; its five commits (`4b004efc` to `e70cb15e`) lie in shard-0 under five reverts (`5a1c12d5` to `7a1e8ee3`).
  `Foundation/NSAttributedString` has one failure and the flag `sendback`.
- ADR-0056: the probe host runs with `SWIFT_DETERMINISTIC_HASHING=1`; `harness/merge-request --retract-chance-passes
  <adr>` exists but no workflow passes it.
- The oracle stage of `area-loop` commits its area's lines of `conformance/quarantine.txt`: run one area at a time
  in a worktree (two shards only after `M4/lists-merge-by-lines`). Never edit the list.
- State files are over their budgets (`tools/state-budget`): they are pruned at M3's completion.
- The shared toolchain tree is built from main's patches (Swift 6.4.3); do not start two `toolchain/build` jobs during
  one `make check`. Runtime: objc4-951.7, with a messenger for aarch64 only until the port merges; from cycle 64 no
  machine judges aarch64 (last main recorded there: `6f5098f4`). The 20 target-app clones exist only under
  `shard-0/apps/`. The official toolchain is `~/.local/toolchains/swift-6.4.3-RELEASE-ubuntu24.04-x86_64`.
- A commit on main while the merge queue judges makes its fast-forward fail (`refused`): commit state only when no
  request is open at the daemon.
- A Fable usage limit stops only the reviewer (`lost` at `review`; resume the run). `API Error: Output blocked by
  content filtering policy` ends a run `lost`; `resumeFromRunId` goes on. simctl's "Unable to establish FIFO" has spent
  three launches: read the job's log first. A cycle killed at 12 hours leaves no record: read the merge log, the
  daemon's results and the run's `journal.jsonl`.
- The pretool hook rejects a Bash command whose program comes from a variable, and one that names a judge output
  (`STATUS.json`, `PASSING.txt`) and opens or writes a file.

## Next three things

1. `M4/objc4-x86_64` (task-loop, critical, alone in shard-3), and nothing else until it has merged; then the full
   check of step 4 on main, timed by step.
2. Then `Combine/fuzz-8` (fuzz-loop, shard-2) beside `Foundation/Threading` (area-loop, critical, continues from
   shard-0 after a sync) and the harness tasks of ADR-0061 in shard-3 (`M4/shards-held` first), one at a time.
3. After a clean `fuzz-8`: `M3/retrospective` (task-loop, critical, shard-3), then the planner's M3 completion record,
   then the compaction of the state files; then `## M4` by ADR-0057 and ADR-0061.

## How to resume

The loop runs on the x86_64 host from cycle 64. `~/.nashi.env` loads the credentials and `ORACLE_HOST` from
`~/.config/nashi/env` (never printed, never copied to the Mac) and holds no stop condition.
In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 63, record not final (input / cache creation / cache read / output):
- supervisor, claude-opus-5-5: 148 / 340.7k / 10.41M / 28.4k
- nashi-helper, claude-sonnet-5-5: 90 / 118.2k / 1.40M / 9.0k
- nashi-helper-critical, claude-sonnet-5-5: 80 / 697.2k / 646.6k / 9.2k
- nashi-implementer-critical, claude-opus-5-5: 204 / 284.5k / 7.01M / 38.0k
- nashi-planner, claude-fable-5-2: 90 / 247.5k / 3.86M / 50.8k
- nashi-probe-author, claude-opus-5-5: 236 / 493.9k / 8.62M / 78.0k
- nashi-reviewer, claude-fable-5-2: 92 / 359.7k / 3.47M / 56.0k
- nashi-spec-author, claude-fable-5-2: 176 / 335.7k / 6.94M / 54.4k

## Recently completed
- 2026-12-06 (cycle 63, STOPPED by the human for a machine migration, no stop at a usage limit): product units merged:
  0; other units merged: 0; sendbacks: 0. The planner's M3 completion check (ADR-0058): not complete, `Combine/fuzz-8`
  queued first, four carried tasks moved to `## M4`, PROMPT_AMENDMENTS item 39 recorded. `Foundation/Threading`: two
  runs `oracle-refused` (status 4), causes cleared in shard-0 (discard; ADR-0059 restoration, with the task
  `M4/oracle-quarantines-changed-probe` queued); run 4 stopped at review. `Combine/fuzz-8` stopped mid-run. The full
  check was stopped unfinished.
- 2026-12-06 (cycle 62, no stop at a usage limit): product units merged: 2; other units merged: 1; sendbacks: 0.
  Three workflow runs; the full check (pass, `d41c5494`, 2 narrowed merges). `M4/helpers-without-waiting` (`task-loop`,
  critical, alone in shard-0, item 37): merged, main `e2e3a51e` (merge daemon, `harness/step`, helpers on Sonnet 5.5);
  11 findings, 3 must-fix, fixed; 8 open in `docs/known-gaps.md`. Then item 38: `Combine/Protocols` (`area-loop`, R64
  regeneration): `queued` as `000001`, the daemon merged it, main `b4ca0748`; 7 findings, 1 must-fix (holdout counts in
  the memo), fixed. `Combine/Buffering` (`area-loop`, R64 regeneration, one probe return): `queued` as `000002`, merged,
  main `31c3a35d`; 11 findings in two reviews, 4 must-fix, fixed or already fixed by the return. Item 37 (g), cycle 62:
  helper tokens 0.87M cache read, 0.77M new input, 0.010M output (the Opus `nashi-helper-critical` line is the
  helpers-without-waiting run, launched before the merge); no result lost to a bad JSON line or a stuck queue.
- 2026-12-06 (cycle 61, no stop at a usage limit): product units merged: 0; other units merged: 2; sendbacks: 0.
  Three workflow runs; no full check due (cycle 64; now due in 62 after the `tools/conform` change). Check of ADR-0050 (e)
  on `Foundation/Threading`'s public probes: every type of another area they name is declared on main. `Foundation/Threading`
  (`area-loop`, critical): `judge-failing` after two probe returns, public 398/401 (1 FAIL `m1_main_properties`, 2
  quarantined), holdout 91/91; 37 findings in 3 reviews, 11 must-fix; commits stay in shard-0. `M4/seed-sensitivity-sweep`
  (`task-loop`, critical): merged, main `07e5ad33`, under the queue's full check; 8 findings, 1 must-fix, fixed.
  `M4/dispatch-main-identity` (`task-loop`, critical, queued this cycle as Threading's blocker): merged, main `1f5370a5`;
  4 findings, 0 must-fix (toolchain: it makes Threading's last failing probe passable). Items 37 and 38 recorded by the human;
  `M4/helpers-without-waiting` queued first for cycle 62. Item 36 (c): must-fix findings per reviewed run, cycle 60: 0.5
  (2 runs), cycle 61: 2.4 (12 in 5 runs; the first spec memo of Fable reviewed), against the base 1.64 of cycles 50 to 53.
- 2026-12-06 (cycle 60, about 10 hours, no stop at a usage limit): product units merged: 1; other
  units merged: 1; sendbacks: 0. Three workflow runs (one lost at launch: `paths` given as a
  string), the full check (pass, `f745f65c`). `M4/target-module-dispatch` (`task-loop`, critical):
  merged, main `791f8d61`; 7 findings, 0 must-fix (gaps in `docs/known-gaps.md`).
  `M4/target-carries-nsdictionary-sources` (`task-loop`, critical): merged, main `752327d4`, under
  the queue's full check; 10 findings, 1 must-fix (an `NSArray` value described by address), fixed;
  two §2 points queued as `M4/nsdictionary-carrier-section2`, the rest in `docs/known-gaps.md`.
- 2026-12-05 (cycle 59, no stop at a usage limit): product units merged: 3; other units merged:
  2; sendbacks: 0. Five workflow runs (one task-loop, one burndown, three area-loop runs of one
  item), three direct merge requests and the planner; no full check due (state files only).
  `M4/spec-author-on-fable` (`task-loop`, critical): merged, main `50f8ee9b`; 4 findings, 1
  must-fix, fixed. Restored from shard-0 and requested: `M4/target-carries-notification-sources`
  (main `db4db48b`, full check) and `Combine/Filtering` (main `592f5278`). `M4/planner-role`
  (`burndown`, critical, restore and conflict resolution): 12 findings, 8 must-fix in the
  planner hook, fixed; refused by the queue (original commit conflicts), merged as
  `M4/planner-role-2`, main `75b32245`, full check. `Foundation/NSArray` (`area-loop`,
  baseline): two runs `lost` at probe-review (the probe author's count), the third merged,
  main `282f9ebb`: 116 public probes fail against the toolchain's Foundation; 11 findings, 6
  must-fix, 4 fixed, 2 probe points queued in the listing line. The planner (item 35 (e))
  wrote ADR-0057 and reordered `## M4`.
