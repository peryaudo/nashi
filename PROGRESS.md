# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-01
Last updated: 2026-12-02 (cycle 50, closed)

## In progress

- Cycles 50 to 52 put product work first (PROMPT_AMENDMENTS item 33): `Combine/fuzz-7`
  is done, so the order is `Foundation/RunLoop`, then the implementing lines of NSNumber,
  NSError, NotificationCenter, NSString, one Foundation area at a time. A harness, judge
  or process task runs only if one of those runs cannot proceed without it; findings
  that would make one are queued. The record of each cycle states the product units
  merged.
- `Foundation/RunLoop` (critical, not baseline, flag `sendback`, 2 failures: a third
  means a changed approach, PROMPT.md section 3) was written, reviewed and fixed twice in
  cycle 50 and sent back both times by a pinned test of `harness/build-daemon`, not by a
  defect of its own. By the human's instruction of 2026-12-02 it is not written again.
  The second run (f2842d22 memo and declarations, f7ec92a7 probes, 9d24f7e9 goldens,
  893b849c implementation; reverted by 9e8affa6, 9951e442, 60ab5a72, f57213c7) is
  restored in shard-0 by four commits of the supervisor that revert the reverts, each
  with the trailer `Item: Foundation/RunLoop`: 73abb2a0, a54215aa, bf67a56c, fe3a62d6
  (the tree equals that of 893b849c; no probe or golden touched by hand). `area-loop`
  continues from what is committed under the trailer, so launch it as usual; its
  implementer still has to add what the second run could not commit: the line of
  `conformance/TARGET_AREAS.txt` and the ProbeKit files of 54ea2e09 (`target.py`:
  `"main-queue": ()`, `TARGET_SETS = ("core", "run-loop")`,
  `PROBE_SETS = {"run_loop": "main-queue"}`), and the judges' tests of 7ebce3c4. The
  check before launch is done on main at 815b0649: with those files of 54ea2e09 in the
  working tree, `harness/build-daemon --self-test` (47 tests) and, through
  `harness/build-request`, `--self-test-builds` (7 tests) passed; the files were put
  back afterwards. If main's `harness/build-daemon` or ProbeKit changes before the
  launch, run the check again (`git diff 54ea2e09^ 54ea2e09 -- conformance/ProbeKit
  conformance/TARGET_AREAS.txt | git apply` in the shard, the two tests, `git restore`).
- The same holds for any later unit sent back by a harness test alone: record the
  hashes of the run and of its reverts here and in the BACKLOG line, restore by
  reverting the reverts with the trailer, run the harness test against the restored
  tree before the launch, and do not write the area again. Before writing a blocking
  harness task, read the unit's diff of the files the test checks, not one assertion.
- shard-0 holds an uncommitted `conformance/quarantine.txt` (seven lines of RunLoop
  probes the oracle quarantined, one a holdout name: `M2/quarantine-holdout-path`); the
  oracle stage of the next run writes and commits it. Do not edit it by hand.
- The build daemon builds the package with the official toolchain, every module of
  `Sources/` for `<arch>-nashi-linux-gnu`, ProbeKit's core and the probe host for the
  target, and the probes of the areas listed in `conformance/TARGET_AREAS.txt` for the
  target. The list is empty until the RunLoop unit merges (item 31).
- The shared toolchain tree is built from main's 23 patches (Swift 6.4.3). Do not start
  two jobs of `toolchain/build` during one `make check`. Runtime: objc4-951.7, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The full check is every fourth cycle, at a milestone completion, and in the cycle after
  a commit that changes a judge (item 32, `harness/CYCLE.md` step 4). Cycle 50 ran it:
  pass on `8db6d749`, the last line of `harness/full-check.jsonl`. The two merges after
  it changed only `harness/build-daemon` and were each judged by the queue's full
  `make check`; the next full run is due in cycle 54 unless a judge changes first. A
  full run on main collides with any merge that lands under it (ADR-0040, ADR-0044).
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: commit state only when no unit is at the queue.
- M3: nineteen areas merged, API coverage 100.0%. `Combine/fuzz-7` ran seeds 0 to 99999
  on one tree with zero diffs: the fuzz condition of section 9.1 M3 holds. Left: the
  three R64 regenerations, the carried tasks, `Combine/FoundationIntegration` (waits for
  M4 areas) and `M3/retrospective`; all wait until cycle 53 (item 33).
- M4 runs beside M3 and first (item 30): the supervisor takes the lines of `## M4` top to
  bottom itself; `tools/next-work --record <id> ok|fail` works for a line of `## M4`.
  Run it in the root worktree, never in the shard. Four baseline areas are merged
  (NSNumber, NSError, NotificationCenter, NSString); each has its implementing line.
  `Foundation/NSAttributedString` has one failure and the flag `sendback`.
- A critical `task-loop` unit takes 2.5 to 4.5 hours, an `area-loop` run of RunLoop took
  3.5 hours new and 1.75 hours with the oracle's cache: three runs fill a cycle.
- A job that stops with simctl's "Unable to establish FIFO" has spent three launches:
  read the job's log before launching the item again.
- `BACKLOG.md`, `NOTES_FOR_HUMAN.md`, `harness/review-findings.jsonl`,
  `docs/known-gaps.md` and `DECISIONS.md` are over their budgets: nothing in them meets
  the pruning rule of step 10 until M3 completes (BACKLOG holds open lines only).
- A cycle the supervisor loop kills at 12 hours leaves no record: keep to three runs and
  read `harness/state/merge-log.jsonl` and the run's `journal.jsonl` to record it.
- The pretool hook rejects a Bash command whose program comes from a variable, and one
  that names a judge output (`STATUS.json`, `PASSING.txt`) and opens or writes a file.

## Next three things

1. `Foundation/RunLoop` (`area-loop`, critical, one reviewer, not baseline) from the
   restored commits in shard-0, as described above. No full check is due.
2. When it has merged: the implementing line of `Foundation/NSNumber` (`area-loop`). If
   its unit builds ProbeKit's objects set, the tests of `harness/build-daemon` now take
   any arrangement of `target.py` (815b0649); before its merge request, run the two
   tests of the daemon in the shard on its tree all the same.
3. Then NSError, NotificationCenter, NSString in that order (item 33 (a)). Everything
   else waits until cycle 53: the R64 regenerations, `M2/quarantine-holdout-path`, the
   `M1/*` tasks, `Foundation/NSAttributedString`, the collections. A run cut off by a
   usage limit or an agent without an answer is `lost`: resume with `resumeFromRunId`.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 50, record not final (input / cache creation / cache read / output):
- supervisor, claude-fable-5-2: 220 / 1.25M / 12.58M / 43.4k
- nashi-fixer-critical, claude-fable-5-2: 214 / 568.8k / 9.30M / 63.5k
- nashi-helper, claude-opus-5-5: 26 / 113.3k / 369.4k / 2.6k
- nashi-helper-critical, claude-opus-5-5: 326 / 854.1k / 6.70M / 51.7k
- nashi-implementer-critical, claude-fable-5-2: 602 / 1.10M / 50.04M / 341.1k
- nashi-probe-author, claude-opus-5-5: 230 / 528.0k / 14.51M / 190.6k
- nashi-reviewer, claude-fable-5-2: 108 / 468.0k / 3.97M / 85.8k
- nashi-spec-author, claude-fable-5-2: 146 / 405.4k / 9.15M / 108.2k

## Recently completed
- 2026-12-02 (cycle 50, no stop at a usage limit, about 10.5 hours): product units
  merged: 0; other units merged: 2 (item 33 (e)). Five workflow runs. `Combine/fuzz-7`
  (`fuzz-loop`): 100,000 cases, zero diffs, clean, nothing to merge. `Foundation/RunLoop`
  (`area-loop`) twice, sent back twice: first by the queue's full `make check` (a test
  of `harness/build-daemon` expected a target build without a run loop), then by the
  gate, because the first fix of that test accepted only two arrangements of
  `target.py` and the unit could not commit its own (the supervisor's task description
  was too narrow). 11 findings each run, 2 and 3 must-fix, fixed in the unit.
  `M4/build-daemon-run-loop-test` and `M4/build-daemon-target-sets-test` (`task-loop`,
  critical, each blocking RunLoop): merged, 6 findings each, none must-fix. The full
  check passed on `8db6d749`. The second RunLoop run is restored in the shard.
- 2026-12-01 (cycle 49, no stop at a usage limit, about 8 hours): two `task-loop` runs,
  three critical units merged with one reviewer each, no full check due.
  `M4/conform-reads-probes-once` (9 findings) and `M4/baseline-holdout-gap` (8 findings),
  none must-fix; `M4/status-records-build` (6 findings, 2 must-fix, both fixed in the
  unit: `make check` runs `tools/conform --target-areas`). Open points are in
  `docs/known-gaps.md` under "Harness".
- 2026-12-01 (cycle 48, no stop at a usage limit, about 5 hours): three workflow runs
  and one resumed, two units merged with one reviewer each. `M4/probe-stage-on-target`
  (`task-loop`, critical): the probes of listed areas are built and judged on the target,
  the list starts empty; 9 findings, 1 must-fix out of scope (STATUS.json does not record
  the build; queued as `M4/status-records-build`). `Combine/Timing` (`area-loop`, probes
  only): 15 public and 4 holdout probes bound `timeout` over `ImmediateScheduler`; 7
  findings, none must-fix. `Foundation/NSAttributedString` (`area-loop`, baseline): lost
  at the fixer, resumed, then sent back by the gate and reverted (ADR-0043). The first
  full check collided with the Timing merge, the second passed (ADR-0044). Queued by the
  human's instructions: `M4/conform-reads-probes-once`, `M4/baseline-holdout-gap`.
- 2026-12-01 (cycle 47): two units merged. `M4/probekit-on-target`, `Foundation/NSString`
  (baseline, second run; 1283 public and 341 holdout probes, 298 fail on Linux).
- 2026-12-01 (cycle 46): three units merged. `Foundation/NotificationCenter` (baseline,
  151 public and 38 holdout probes, 35 fail on Linux), `Combine/fuzz-6` (one diff,
  s50319, fixed); `M4/probe-stage-on-target` lost and split by ADR-0042.
