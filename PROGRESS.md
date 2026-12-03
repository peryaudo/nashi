# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-02
Last updated: 2026-12-03 (cycle 53, closed)

## In progress

- `Foundation/NSError` has three judged failures (ADR-0047, 0048, 0049; `tools/next-work`
  advises `change-approach`). The change is made: `M4/area-loop-probe-findings-return`
  merged (main `bc3ec783`), so `area-loop` now returns must-fix findings in probes to the
  probe author and ends `judge-failing` (`harness/CYCLE.md` step 7) in place of a merge
  request that can only fail. The unit's sixteen commits (`07983642` to `19384c6f`) lie
  in shard-0 under sixteen reverts (`3a264283` to `124d73f2`). Do not write it again:
  revert those reverts one by one, newest first (`124d73f2` first), each commit with the
  trailer `Item: Foundation/NSError`, then launch `area-loop` (`critical: true`). The
  BACKLOG line holds what the probe author and the implementer owe. Tell the
  implementer nothing of the holdout. A fourth judged failure goes to `docs/stuck/`.
- `Foundation/NotificationCenter` was sent back once (ADR-0050): its probes name types of
  `Foundation/NSString`, `Foundation/Threading` and `Foundation/NSCoding`. It waits for
  those three on the target; its five commits (`4b004efc` to `e70cb15e`) lie in shard-0
  under five reverts (`5a1c12d5` to `7a1e8ee3`) and are restored then.
- Before an implementing line of Foundation is launched, read which types of other areas
  its public probes name (ADR-0050 (e)): build the area's probes for the target through
  the build daemon and read the diagnostics. `Foundation/NSString` is next in the order
  and has not been checked yet.
- An agent can end with `API Error: Output blocked by content filtering policy` (cycle
  52, NSError's error texts): the run comes back `lost` and `resumeFromRunId` goes on.
- A `task-loop` run of a critical unit under `Sources/Foundation/Bridge/` took 4 hours.
- `conformance/TARGET_AREAS.txt` lists `Foundation/RunLoop` and `Foundation/NSNumber`:
  their probes are built and judged on the target (item 31). An implementing unit adds
  its own line; its merge is judged by the queue's full `make check`, about 50 minutes.
- An implementing line of Foundation is launched with `critical: true` when its unit
  will reach `Sources/Foundation/Bridge/` (bridging to a Swift type): NSNumber did, and
  NSError (the bridging of a Swift `Error`) and NSString will.
- A unit sent back for something outside its own work, or for one narrow failure of the
  queue's `make check`, is not written again: record the failure, restore it in shard-0
  by reverting the reverts of `harness/item revert` one by one, each commit with the
  unit's trailer, then either run `harness/merge-request --json --item <id> --reviewers 1
  --area <id>` in the shard (nothing to repair: RunLoop, ADR-0046) or run `burndown`
  with the group id equal to the unit id and a hint that names the failing test, so that
  the fix lands on the restored commits (NSNumber). Before a blocking harness task is
  written, read the unit's diff of the files the test checks, not one assertion.
- The oracle stage of `area-loop` commits the daemon's lines of `conformance/quarantine.txt`
  for its own area since cycle 53 (`f90c11c9`). Two units that both hold uncommitted
  lines there each end `lost`: run one area at a time. Never edit the list.
- A fixer that ran only a filtered test suite let NSNumber fail the queue's check: a
  hint to `burndown` should ask for `harness/build-request --test` without a filter.
- The build daemon builds the package with the official toolchain, every module of
  `Sources/` for `<arch>-nashi-linux-gnu`, ProbeKit's core and run-loop sets and the
  probe host for the target, and the probes of the listed areas for the target.
- The shared toolchain tree is built from main's 23 patches (Swift 6.4.3). Do not start
  two jobs of `toolchain/build` during one `make check`. Runtime: objc4-951.7, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- The full check is every fourth cycle, at a milestone completion, and in the cycle after
  a commit that changes a judge (item 32, `harness/CYCLE.md` step 4). The last full run
  on main was cycle 50 (`8db6d749`); cycles 51 to 53 ran none and changed no judge
  named there. Cycle 53 merged two units under the scope `lint harness`. The next is
  due in cycle 54. A full run on main collides with any merge that lands under it (ADR-0044).
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: commit state only when no unit is at the queue.
- M3: nineteen areas merged, API coverage 100.0%, the fuzz condition holds (cycle 50).
  Left: the three R64 regenerations, the carried tasks, `Combine/FoundationIntegration`
  (waits for M4 areas) and `M3/retrospective`.
- M4 runs beside M3 and first (item 30): the supervisor takes the lines of `## M4` top to
  bottom itself; `tools/next-work --record <id> ok|fail` works for a line of `## M4`.
  Run it in the root worktree, never in the shard. Baseline areas merged and waiting
  for their implementing line: NSError (three failures), NotificationCenter (one),
  NSString. `Foundation/NSAttributedString` has one failure and the flag `sendback`.
- An `area-loop` run of an implementing line took 1.5 hours from restored commits
  (RunLoop, NSError) and 2 to 3.5 hours written new (NSNumber, NotificationCenter), a
  critical `task-loop` run on `area-loop.js` 3 to 3.5 hours: three runs fill a cycle.
- A job that stops with simctl's "Unable to establish FIFO" has spent three launches:
  read the job's log before launching the item again.
- `BACKLOG.md`, `NOTES_FOR_HUMAN.md`, `harness/review-findings.jsonl`,
  `docs/known-gaps.md`, `DECISIONS.md` and this file are over their budgets: nothing
  more in them meets the pruning rule of step 10 until M3 completes.
- A cycle the supervisor loop kills at 12 hours leaves no record: keep to three runs and
  read `harness/state/merge-log.jsonl` and the run's `journal.jsonl` to record it.
- The pretool hook rejects a Bash command whose program comes from a variable, and one
  that names a judge output (`STATUS.json`, `PASSING.txt`) and opens or writes a file.

## Next three things

1. `tools/preflight` (last run 2026-12-02) and the full `make check` on main, due in
   cycle 54; launch nothing that reaches the merge queue while it runs (ADR-0044).
2. `Foundation/NSError` again: restore the unit in shard-0 as described above, then
   `area-loop` (`critical: true`, one reviewer, not baseline). When it has returned:
   `Foundation/NSString` after the check of ADR-0050 (e), then `Foundation/Threading`
   (baseline unit first) and `Foundation/NSCoding`, then `Foundation/NotificationCenter`.
3. Beside them, by items 22 (f) and 30, one slot in three: `rule-amend` for the kind
   `special-casing`, `Foundation/NSNumberUnsignedReading` (probes only),
   `M4/notices-ported-algorithms`, the R64 regenerations, `M2/quarantine-holdout-path`.
   A run cut off by a usage limit or an agent without an answer is `lost`: resume with
   `resumeFromRunId`.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 53, record not final (input / cache creation / cache read / output):
- supervisor, claude-fable-5-2: 120 / 905.8k / 7.35M / 32.1k
- nashi-fixer-critical, claude-fable-5-2: 394 / 663.8k / 24.37M / 162.4k
- nashi-helper-critical, claude-opus-5-5: 484 / 1.17M / 8.89M / 74.6k
- nashi-implementer-critical, claude-fable-5-2: 460 / 900.4k / 33.25M / 250.5k
- nashi-probe-author, claude-opus-5-5: 158 / 437.8k / 8.10M / 102.4k
- nashi-reviewer, claude-fable-5-2: 120 / 602.3k / 4.60M / 87.9k
- nashi-spec-author, claude-fable-5-2: 174 / 411.1k / 8.99M / 86.1k

## Recently completed
- 2026-12-03 (cycle 53, no stop at a usage limit, about 10.5 hours): product units
  merged: 0; other units merged: 2. Five workflow runs, no full check due.
  `Foundation/NSError` (`area-loop`, critical) twice from restored commits, sent back
  twice by the gate: holdout probes read Mach codes no public probe reads (public 236
  of 237 then 282 of 283, holdout 59 of 60 then 70 of 72; 7 and 5 findings, 2 must-fix
  each, none the fixer could fix; ADR-0048, ADR-0049). `Foundation/NotificationCenter`
  (`area-loop`, critical): sent back by the queue's `make check` at the ratchet, its
  probes name types of three other areas (11 findings, 2 must-fix, 1 fixed; ADR-0050).
  `M4/oracle-stage-commits-quarantine` (`task-loop`, critical): merged, main `f90c11c9`,
  6 findings, 2 must-fix fixed. `M4/area-loop-probe-findings-return` (`task-loop`,
  critical, blocks NSError): merged, main `bc3ec783`, 10 findings, 4 must-fix fixed.
- 2026-12-02 (cycle 52, no stop at a usage limit, about 7.5 hours): product units
  merged: 1; other units merged: 0 (item 33 (e)). Two workflow runs, the first resumed
  twice. `Foundation/NSError` (`area-loop`, critical): lost at the implementer and at
  the fixer to an API error (output blocked by content filtering), resumed, then sent
  back by the queue's `make check` at the ratchet and reverted: public 226 of 227 pass
  on the target (1 quarantined), holdout 54 of 57; 10 findings, 4 must-fix, 3 fixed, 1
  in a probe left to the probe author (ADR-0047). `M4/target-declares-nsmutablearray`
  (`task-loop`, critical, blocks NSError and NotificationCenter): merged, main
  `f60d0ae6`, 6 findings, none must-fix.
- 2026-12-02 (cycle 51, no stop at a usage limit, about 7 hours): product units merged:
  2; other units merged: 0 (item 33 (e)). Three workflow runs and one merge request by
  the supervisor. `Foundation/RunLoop` (`area-loop`, critical): sent back a third time,
  by the gate, because the oracle daemon's seven quarantine lines were never committed;
  restored, the list committed as written, merged through `harness/merge-request`
  (ADR-0046; 223 public probes pass on the target, 6 public and 1 holdout quarantined;
  10 findings, none must-fix). `Foundation/NSNumber` (`area-loop`, critical): sent back
  by the queue's `make check` (two tests build Foundation against a stand-in without
  `Decimal.FormatStyle`, which the fixer's last commit used; 6 findings, 1 must-fix,
  fixed); restored and repaired by `burndown` on the restored commits, merged: 435
  public and 118 holdout probes pass on the target (7 findings, 1 must-fix, fixed:
  `NSCoding` and `NSSecureCoding` are Objective-C protocols). Queued:
  `Foundation/NSNumberUnsignedReading`, `M4/oracle-stage-commits-quarantine`,
  `M4/notices-ported-algorithms`.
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
