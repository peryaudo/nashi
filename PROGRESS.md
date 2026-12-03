# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-03
Last updated: 2026-12-03 (cycle 54, closed)

## In progress

- Item 34 holds: every role but `nashi-reviewer` and `nashi-adjudicator` runs on Opus 5.5
  since `M4/roles-on-opus` merged (main `49eb1a8e`), the supervisor from cycle 55. NOT DONE: the
  loop that is running (pid 218646) was started from the old script and launches every
  cycle on Fable 5.2 until it is stopped between two cycles and started again
  (`tmux new-window -d -n nashi-supervisor harness/supervisor`); the supervisor's attempt
  at the close of cycle 54 was denied by the permission classifier, so the human or the
  supervising session does it. `tools/usage-log` accepts a Fable supervisor through
  cycle 55 only: from cycle 56 `make check` fails on it. The supervisor on Opus
  does not decide alone a question of §2, a row of §3 that changes a rule, or an ADR that
  reads a rule in a new way (item 34 (c)): `NOTES_FOR_HUMAN.md`, or `nashi-adjudicator`.
- Item 34 (d), cycles 55 to 59: the record of each cycle reports sendbacks, must-fix
  findings per unit, runs per merged unit, and tokens per role and model. Base, cycles 50
  to 53: 8 sendbacks; 23 must-fix findings in 14 reviewed runs (1.64 a run); 7 merged
  units in 10 runs of their own (1.43), 14 reviewed runs in all (2.0 per merged unit);
  tokens, cache read / output, four cycles together: supervisor (Fable) 37.4M / 150.5k,
  implementer-critical (Fable) 155.7M / 1006.2k, fixer-critical (Fable) 46.1M / 333.7k,
  spec author (Fable) 25.7M / 274.4k, reviewer (Fable) 13.9M / 285.6k, probe author
  (Opus) 31.5M / 365.2k, helper-critical (Opus) 24.5M / 195.9k, helper (Opus) 0.4M / 2.6k.
  Double the base or more in sendbacks or must-fix per unit goes to `NOTES_FOR_HUMAN.md`.
- `conformance/TARGET_AREAS.txt` lists `Foundation/RunLoop`, `NSNumber`, `NSError` and
  `NSString`. An implementing unit adds its own line; its merge is judged by the queue's
  full `make check`, about 50 minutes. Such a line is launched with `critical: true` when
  it reaches `Sources/Foundation/Bridge/`.
- Before an implementing line of Foundation is launched, read which types of other areas
  its public probes name (ADR-0050 (e)); for NSString a search of the probes for type
  names against the declarations under `Sources/Foundation/` was enough.
- R68 (cycle 54) has the reviewer send a domain the probes only sample back to the probe
  author: NSString took two returns and 7.5 hours in one run, and merged. Leave a cycle
  room for that: one implementing line and two short runs.
- The full check is every fourth cycle (item 32). It ran in cycle 54: failed on `fade75f4`
  for the supervisor's own edit of `harness/CYCLE.md` (ADR-0051), passed on `f5790554`.
  The next is due in cycle 58. After an edit of `harness/CYCLE.md` run
  `python3 harness/tests/test_workflow_merge.py` before the commit.
- M4 runs beside M3 and first (item 30): the supervisor takes the lines of `## M4` top to
  bottom itself; `tools/next-work --record <id> ok|fail` works for a line of `## M4`.
  Run it in the root worktree, never in the shard. `Foundation/NotificationCenter` (one
  failure) waits for Threading and NSCoding; `Foundation/NSAttributedString` has one
  failure and the flag `sendback`.
- `PROGRESS.md`, `BACKLOG.md`, `NOTES_FOR_HUMAN.md`, `harness/review-findings.jsonl`,
  `docs/known-gaps.md` and `DECISIONS.md` are over their budgets: nothing more in them
  meets the pruning rule of step 10 until M3 completes.
- `Foundation/NotificationCenter` was sent back once (ADR-0050): its probes name types of
  `Foundation/NSString`, `Foundation/Threading` and `Foundation/NSCoding`. It waits for
  those three on the target; its five commits (`4b004efc` to `e70cb15e`) lie in shard-0
  under five reverts (`5a1c12d5` to `7a1e8ee3`) and are restored then.
- An agent can end with `API Error: Output blocked by content filtering policy` (cycle
  52, NSError's error texts): the run comes back `lost` and `resumeFromRunId` goes on.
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
- The build daemon builds the package with the official toolchain, every module of
  `Sources/` for `<arch>-nashi-linux-gnu`, ProbeKit's core and run-loop sets and the
  probe host for the target, and the probes of the listed areas for the target.
- The shared toolchain tree is built from main's 23 patches (Swift 6.4.3). Do not start
  two jobs of `toolchain/build` during one `make check`. Runtime: objc4-951.7, aarch64 only.
- The 20 target-app clones (1.9 GB, gitignored) exist only under `shard-0/apps/`.
- A commit on main while the merge queue judges makes its fast-forward fail and the unit
  comes back `refused`: commit state only when no unit is at the queue.
- M3: nineteen areas merged, API coverage 100.0%, the fuzz condition holds (cycle 50).
  Left: the three R64 regenerations, the carried tasks, `Combine/FoundationIntegration`
  (waits for M4 areas) and `M3/retrospective`.
- A job that stops with simctl's "Unable to establish FIFO" has spent three launches:
  read the job's log before launching the item again.
- A cycle the supervisor loop kills at 12 hours leaves no record: keep to three runs and
  read `harness/state/merge-log.jsonl` and the run's `journal.jsonl` to record it.
- The pretool hook rejects a Bash command whose program comes from a variable, and one
  that names a judge output (`STATUS.json`, `PASSING.txt`) and opens or writes a file.

## Next three things

1. `Foundation/Threading`: the baseline unit (`area-loop`, `baseline: true`), then its
   implementing line; then `Foundation/NSCoding` after the check of ADR-0050 (e); then
   `Foundation/NotificationCenter`, restored in shard-0 from its five commits by reverting
   the reverts `7a1e8ee3` to `5a1c12d5`, newest first, each with the unit's trailer.
2. Beside them: `M4/notices-ported-algorithms` (ordinary, `NOTICE` for ADR-0052), then
   `M4/license-check-adapted-kind`; between two Foundation lines the probes-only areas
   `Foundation/NSStringUnrecordedPoints` and `Foundation/NSNumberUnsignedReading`.
3. One slot in three (items 22 (f) and 30): the R64 regenerations,
   `M2/quarantine-holdout-path`. A run cut off by a usage limit or an agent without an
   answer is `lost`: resume with `resumeFromRunId`.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 54, record not final (input / cache creation / cache read / output):
- supervisor, claude-fable-5-2: 204 / 1.37M / 12.98M / 41.0k
- nashi-fixer-critical, claude-fable-5-2: 148 / 351.6k / 8.32M / 56.1k
- nashi-fixer-critical, claude-opus-5-5: 86 / 212.3k / 2.39M / 13.1k
- nashi-helper-critical, claude-opus-5-5: 398 / 1.15M / 7.32M / 65.3k
- nashi-implementer-critical, claude-fable-5-2: 676 / 1.12M / 55.92M / 305.5k
- nashi-implementer-critical, claude-opus-5-5: 150 / 139.7k / 7.74M / 38.1k
- nashi-probe-author, claude-opus-5-5: 284 / 658.4k / 12.62M / 170.7k
- nashi-reviewer, claude-fable-5-2: 236 / 893.1k / 13.07M / 152.9k
- nashi-rule-amend, claude-fable-5-2: 68 / 193.6k / 2.23M / 25.8k
- nashi-spec-author, claude-fable-5-2: 134 / 433.3k / 10.68M / 104.1k

## Recently completed
- 2026-12-03 (cycle 54, no stop at a usage limit, about 9.5 hours): product units
  merged: 2; other units merged: 2; sendbacks: 0. Four workflow runs and the full check.
  `Foundation/NSError` (`area-loop`, critical, restored from its sixteen commits):
  merged on its fourth run, main `76d863d4`, 5 findings, none must-fix, no probe return.
  `Foundation/NSString` (`area-loop`, critical): merged, main `1d213d47`, 1764 public
  probes pass and the gate held on the holdout; three reviews (10, 11 and 6 findings; 3,
  6 and 4 must-fix), two returns to the probe author under R68, 162 probes recorded
  again or new; open points queued as `Foundation/NSStringUnrecordedPoints`,
  `M4/license-check-adapted-kind` and in `M4/notices-ported-algorithms` (ADR-0052).
  `rule-amend-27`: merged, main `9667dbfa`, R68 for the kind `special-casing`.
  `M4/roles-on-opus` (`task-loop`, critical, item 34): merged, main `49eb1a8e`, 4
  findings, 1 must-fix, fixed; its implementer and fixer ran on Opus 5.5 under the
  `-critical` roles, launched from a copy of `task-loop.js` with those two models
  changed, because the hook lets only those roles edit `.claude/` and `harness/`. The
  full check failed once for the supervisor's edit of `harness/CYCLE.md` and passed
  after its correction (ADR-0051).
- 2026-12-03 (cycle 53, no stop at a usage limit, about 6.5 hours): product units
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
