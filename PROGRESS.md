# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-02
Last updated: 2026-12-02 (cycle 52, closed)

## In progress

- The three cycles of product work first (PROMPT_AMENDMENTS item 33) ended with cycle 52:
  from cycle 53 the order of items 22 (f) and 30 holds again and the waiting tasks are
  taken up. The order of the implementing lines stays NSError, NotificationCenter,
  NSString, one Foundation area at a time.
- `Foundation/NSError` was sent back in cycle 52 (ADR-0047, first judged failure). Its
  eight commits (`5e5d0c96` to `299e16d9`: memo, probes, goldens, quarantine line,
  implementation, the fixer's traps) lie in shard-0 under eight reverts (`e78f03b4` to
  `f1e92101`). Do not write it again: restore it by reverting those reverts one by one,
  newest first, each commit with the trailer `Item: Foundation/NSError`, then launch
  `area-loop` (`critical: true`), which goes on from those commits. `NSMutableArray` is
  on the target now (main `f60d0ae6`). What still keeps the gate shut is the probe
  author's: public probes of the system-domain texts (the unit traps on a Cocoa, POSIX
  or Mach code it has no golden for) and the order-dependent
  `q5_description_several_entries`; the BACKLOG line says so. Tell the implementer
  nothing of the holdout.
- Twice in cycle 52 an agent ended with `API Error: Output blocked by content filtering
  policy` (implementer, then fixer, both on NSError's error texts): the run comes back
  `lost` at that stage and `resumeFromRunId` went on both times.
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
- The oracle stage of `area-loop` commits goldens and not the daemon's change of
  `conformance/quarantine.txt` when the run is answered from the cache
  (`M4/oracle-stage-commits-quarantine`, queued for cycle 53). After a run, look at
  `git status` in the shard: when the list is modified and uncommitted, commit it
  unchanged under the unit's trailer before the merge request. Never edit it.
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
  on main was cycle 50 (`8db6d749`); cycles 51 and 52 ran none and changed no judge
  named there, and every merge was judged by the queue's full `make check`. The next is
  due in cycle 54. A full run on main collides with any merge that lands under it (ADR-0044).
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: commit state only when no unit is at the queue.
- M3: nineteen areas merged, API coverage 100.0%, the fuzz condition holds (cycle 50).
  Left: the three R64 regenerations, the carried tasks, `Combine/FoundationIntegration`
  (waits for M4 areas) and `M3/retrospective`.
- M4 runs beside M3 and first (item 30): the supervisor takes the lines of `## M4` top to
  bottom itself; `tools/next-work --record <id> ok|fail` works for a line of `## M4`.
  Run it in the root worktree, never in the shard. Baseline areas merged and waiting
  for their implementing line: NSError (sent back once), NotificationCenter, NSString.
  `Foundation/NSAttributedString` has one failure and the flag `sendback`.
- An `area-loop` run of an implementing line took 1.5 hours (RunLoop, from restored
  commits) and 2 hours (NSNumber), a `burndown` run 2.4 hours, a merge request by hand
  50 minutes: three runs fill a cycle.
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

1. `Foundation/NSError` again: restore the unit in shard-0 as described above, then
   `area-loop` (`critical: true`, one reviewer, not baseline). No full check is due.
2. When it has merged: `Foundation/NotificationCenter`, then `Foundation/NSString`.
3. Beside them, by items 22 (f) and 30: `rule-amend` for the kind `special-casing` (five
   findings), `M4/oracle-stage-commits-quarantine`, `Foundation/NSNumberUnsignedReading`
   (probes only), `M4/notices-ported-algorithms`, the R64 regenerations,
   `M2/quarantine-holdout-path`. A run cut off by a usage limit or an agent without an
   answer is `lost`: resume with `resumeFromRunId`.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 52, record not final (input / cache creation / cache read / output):
- supervisor, claude-fable-5-2: 116 / 993.4k / 6.39M / 24.5k
- nashi-fixer-critical, claude-fable-5-2: 158 / 306.4k / 6.66M / 68.2k
- nashi-helper-critical, claude-opus-5-5: 206 / 448.8k / 4.02M / 29.6k
- nashi-implementer-critical, claude-fable-5-2: 420 / 734.7k / 38.82M / 231.1k
- nashi-probe-author, claude-opus-5-5: 92 / 198.7k / 3.44M / 32.0k
- nashi-reviewer, claude-fable-5-2: 38 / 234.7k / 1.34M / 31.6k
- nashi-spec-author, claude-fable-5-2: 68 / 181.4k / 3.99M / 40.8k

## Recently completed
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
