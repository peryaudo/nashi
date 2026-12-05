# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-05
Last updated: 2026-12-05 (cycle 58, closed)

## In progress

- Item 34 holds: every role but `nashi-reviewer` and `nashi-adjudicator` runs on Opus 5.5
  (main `49eb1a8e`); cycle 56 was the first with the supervisor on Opus. The supervisor on Opus does not
  decide alone a question of §2, a row of §3 that changes a rule, or an ADR that reads a
  rule in a new way (item 34 (c)): `NOTES_FOR_HUMAN.md`, or `nashi-adjudicator`.
- Item 34 (d), cycles 55 to 59: the record of each cycle reports sendbacks, must-fix
  findings per unit, runs per merged unit, and tokens per role and model. Base, cycles 50
  to 53: 8 sendbacks; 23 must-fix findings in 14 reviewed runs (1.64 a run); 7 merged
  units in 10 runs of their own (1.43), 14 reviewed runs in all (2.0 per merged unit);
  tokens, cache read / output, four cycles together: supervisor (Fable) 37.4M / 150.5k,
  implementer-critical (Fable) 155.7M / 1006.2k, fixer-critical (Fable) 46.1M / 333.7k,
  spec author (Fable) 25.7M / 274.4k, reviewer (Fable) 13.9M / 285.6k, probe author
  (Opus) 31.5M / 365.2k, helper-critical (Opus) 24.5M / 195.9k, helper (Opus) 0.4M / 2.6k.
  Double the base or more in sendbacks or must-fix per unit goes to `NOTES_FOR_HUMAN.md`.
  Cycle 55: 0 sendbacks; 6 must-fix findings in 3 reviewed runs (2.0 a run); 3 merged
  units in 4 runs of their own (1.33), 3 reviewed runs (1.0 per merged unit).
  Cycle 56: 0 sendbacks; 15 must-fix findings in 3 reviewed runs (5.0 a run, over double
  the base: noted for the human; 12 of them NSCoding's baseline review, mostly missing
  probes); 2 merged units in 3 runs of their own (1.5), 3 reviewed runs (1.5 per merged unit).
  Cycle 57 (record written in cycle 58; the loop ended it at 12 hours): 3 sendbacks (two at
  the flaky ratchet of ADR-0056, `M4/planner-role` under the same full check); 10 must-fix
  findings in 4 reviewed runs (2.5 a run); 1 merged unit (`Foundation/NSDictionary`
  baseline) in 1 run of its own, 4 reviewed runs (4.0 per merged unit).
  Cycle 58: 2 sendbacks (both `M4/probe-host-fixed-hash-seed`: the workflow's request
  lacked `--retract-chance-passes 56`, then `readme-check` after the retraction); 1 must-fix
  finding in 2 reviewed runs (0.5 a run); 1 merged unit in 2 workflow runs and 1 direct
  request (3 runs), 2 reviewed runs (2.0 per merged unit).
- `conformance/TARGET_AREAS.txt` lists `Foundation/RunLoop`, `NSNumber`, `NSError` and
  `NSString`; `Foundation/Threading`, `NSCoding` and `NSDictionary` are merged baseline areas.
  The order of the Foundation lines is ADR-0055 (d) (carriers, then listing units), to be
  reviewed by the planner once `M4/planner-role` merges (item 35 (e)). The carrier tasks and
  every Foundation area touch `api-docs/Foundation.json`: never beside one another. An
  implementing unit adds its own line; its merge is judged by the queue's full `make check`,
  about 75 minutes. Such a line is launched with `critical: true` when it reaches
  `Sources/Foundation/Bridge/`.
- Before an implementing line of Foundation is launched, read which types of other areas
  its public probes name (ADR-0050 (e)); for NSString a search of the probes for type
  names against the declarations under `Sources/Foundation/` was enough.
- R68 (cycle 54) has the reviewer send a domain the probes only sample back to the probe
  author: NSString took two returns and 7.5 hours in one run, and merged. Leave a cycle
  room for that: one implementing line and two short runs.
- The full check is every fourth cycle (item 32). Cycle 58's run failed on `e6abab91` at
  the seed-dependent ratchet (a flake, `missed: false`); the queue's full `make check` then
  passed on `05b5f9f9` with the pin merged (`harness/state/full-check-pass`). The next is due
  in cycle 62, and in cycle 59 because a judge changed (`tools/conform`, `harness/merge-request`).
  After an edit of `harness/CYCLE.md` run `python3 harness/tests/test_workflow_merge.py` before the commit.
- ADR-0056 holds: the probe host runs with `SWIFT_DETERMINISTIC_HASHING=1` (main `05b5f9f9`);
  one holdout line of `Foundation/NSDictionary` was retracted. `harness/merge-request
  --retract-chance-passes <adr>` exists, but no workflow passes it: cycle 58 ran burndown from a
  scratch copy that added it for that one unit. `M4/seed-sensitivity-sweep` is open (non-gating).
- ADR-0055 carried, unlisted areas: 0 (no carrier has merged yet).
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
- A redraw of a baseline area's holdout may move holdout probes to the public set: the
  oracle run then writes the public golden and removes the holdout one (ADR-0053).
- A Fable usage limit stops only the reviewer: the run comes back `lost` at `review`
  and the session waits for the reset (cycle 55: about 13 hours); resume the run.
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

1. `M4/spec-author-on-fable` (critical `task-loop`, item 36 (b)), first of the open tasks;
   then `M4/planner-role` (sendback; its sendback in cycle 57 was the flaky ratchet, not its
   code): restore it in shard-0 by reverting `35dc7944` and `c8b05abb` one by one with its
   trailer, merging the usage-log table with spec-author's change, then `harness/merge-request
   --json --item M4/planner-role --reviewers 1` in the shard. After it merges, launch the
   planner once on the open lines of `## M4` (item 35 (e)).
2. `M4/target-carries-notification-sources` (sendback at the flaky ratchet only, cycle 57):
   restore its commits from shard-0 the same way and resubmit; then the ADR-0055 order
   (`M4/target-carries-nsdictionary-sources`, Threading, ...), as the planner reviews it.
3. `Combine/Filtering` (sendback at the flaky ratchet in cycle 57): restore and resubmit
   in a slot of one in three (items 22 (f), 30).

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 58, record not final (input / cache creation / cache read / output):
- supervisor, claude-opus-5-5: 216 / 695.3k / 11.66M / 27.3k
- nashi-fixer-critical, claude-opus-5-5: 152 / 141.7k / 4.60M / 18.8k
- nashi-helper-critical, claude-opus-5-5: 258 / 324.2k / 5.34M / 35.1k
- nashi-implementer-critical, claude-opus-5-5: 216 / 226.1k / 10.43M / 45.6k
- nashi-reviewer, claude-fable-5-2: 74 / 238.6k / 3.12M / 41.8k

## Recently completed
- 2026-12-05 (cycle 58, about 10.5 hours, no stop at a usage limit): product units merged: 0;
  other units merged: 1; sendbacks: 2. Two workflow runs, one direct merge request, the full
  check. Recorded cycle 57's end (killed at 12 hours: `M4/planner-role` sent back, reverted).
  Full check failed at the seed-dependent ratchet (ADR-0056). `M4/probe-host-fixed-hash-seed`
  (`burndown`, critical): the first run's request lacked the retraction flag and was sent back;
  restored (`803d7378`) and requested with `--retract-chance-passes 56`, sent back at
  `readme-check` (the retraction left README's status block behind); a second run (scratch copy
  of burndown that passes the flag) fixed `harness/merge-request` and condition 2 of the
  retraction and merged, main `05b5f9f9`, under the full `make check`; 10 and 7 findings, 0 and
  1 must-fix (fixed).
- 2026-12-04 (cycle 57, killed at 12 hours; recorded in cycles 57 and 58): `Foundation/NSDictionary`
  baseline merged (main `f20d9cc9`, 254 public probes fail against the toolchain's Foundation);
  `M4/target-carries-notification-sources`, `Combine/Filtering` and `M4/planner-role` sent back
  by the flaky ratchet; ADR-0055 and ADR-0056 (adjudicated); items 35 and 36 queued.
- 2026-12-04 (cycle 56, about 6 hours, no stop at a usage limit, the first cycle with the
  supervisor on Opus 5.5): product units merged: 1; other units merged: 1; sendbacks: 0.
  Three workflow runs and one adjudication; no full check due. `Foundation/NSCoding`
  (`area-loop`, baseline): first run `oracle-refused` with status 4 (two probes the first
  oracle run quarantined, repaired by the probe author, still named by the quarantine
  list); the supervisor discarded them with `tools/conform --discard` (ADR-0038), second
  run merged, main `5e0fe98a`: 385 public and 144 holdout probe files, 158 public fail
  against the toolchain's Foundation; 14 and 14 findings, 6 and 6 must-fix, four probe
  points queued in the implementing line. `M4/license-check-adapted-kind` (`task-loop`,
  critical): merged, main `3027061b`; 7 findings, 3 must-fix, fixed. ADR-0054
  (`nashi-adjudicator`): the Threading and NotificationCenter cycle is broken by carrying
  NotificationCenter's sources to main unlisted; NSDictionary goes first.
- 2026-12-04 (cycle 55, about 20.5 hours, of which about 13 stopped at the Fable usage
  limit): product units merged: 1; other units merged: 2; sendbacks: 0. Four workflow
  runs, one resumed; no full check due. `Foundation/Threading` (`area-loop`, baseline):
  first run `oracle-refused` with status 4 (the redraw moved 40 holdout probes to the
  public set and the oracle run refused their goldens); after the oracle task a second
  run, `lost` at the review to the usage limit, resumed, merged, main `c0dd9ae2`: 350
  public and 79 holdout probes, 51 public fail against the toolchain's Foundation; 11
  findings, 3 must-fix, fixed in the memo, four points left to the probe author and
  queued in the implementing line. `M4/oracle-moved-holdout-golden` (`task-loop`,
  critical, blocked Threading, ADR-0053): merged, main `a00a0333`, under the queue's
  full check; 7 findings, 2 must-fix, fixed. `M4/notices-ported-algorithms`
  (`task-loop`): merged, main `955124ba`; 6 findings, 1 must-fix, fixed.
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
