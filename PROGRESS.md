# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-06
Last updated: 2026-12-06 (cycle 61, closed)

## In progress

- CYCLE 62 STARTS WITH `M4/helpers-without-waiting` (PROMPT_AMENDMENTS item 37 (f), critical `task-loop`, head of
  `## M4`): launched before any other unit and alone in shard-0; nothing else shares the shard until it returns. Cycle 61
  left the shard empty for it (no run in flight at its close). Pass `paths` as the JSON array of its BACKLOG line.
- Then item 38: the open lines of `## M3` run before any `## M4` line, in their order, one Combine area at a time (the
  order is written in the `## M3` header of `BACKLOG.md`); an M4 line only beside them, in a slot they cannot use, never on
  their paths. The carried M1/M2 tasks are sorted by the planner at M3's completion check (item 38 (b)).
- Item 37 (g): for the three cycles after its merge, the cycle record gives the helper tokens (both helper roles: cache
  read, new input, output) against cycles 56 to 60 (35M, 4.5M, 0.30M) and every result lost to a bad JSON line or a
  stuck queue; more than one malformed helper line in those cycles puts the helpers back on Opus 5.5 (item 37 (e)).
- `Foundation/Threading` ended `judge-failing` in cycle 61 (public 398/401, holdout 91/91): its commits stay in shard-0
  and the next run continues from them; its blocker `M4/dispatch-main-identity` merged (main `1f5370a5`). Until then
  shard-0's `Locks.swift` (`Date.distantPast`) breaks `FoundationBridgeTests` there: the next Threading run must fix it.
  A second `judge-failing` in a row is decided by §3 (with the planner, item 35 (c)).
- After an edit of `harness/CYCLE.md` run `python3 harness/tests/test_workflow_merge.py` before the commit.
- The full check is due in cycle 62: `tools/conform` changed in cycle 61 (`M4/seed-sensitivity-sweep`, main `07e5ad33`).
- Item 34 holds, amended by items 35 and 36: `nashi-reviewer`, `nashi-adjudicator`,
  `nashi-spec-author` (from cycle 59, main `e35c1d89`) and `nashi-planner` (main `75b32245`)
  run on Fable 5.2, every other role on Opus 5.5. The supervisor on Opus does not
  decide alone a question of §2, a row of §3 that changes a rule, or an ADR that reads a
  rule in a new way: it asks the planner first (item 35 (c)).
- Item 34 (d) ended with cycle 59 (figures in the cycle records of git history). Its base, cycles
  50 to 53: 1.64 must-fix findings per reviewed run.
- `task-loop` takes `paths` as a JSON array of globs, never a comma-joined string (cycle 60: the
  string form ended the run `lost` at once).
- ADR-0057 (the planner, item 35 (e), cycle 59) orders the open lines of `## M4`: one Foundation
  chain taken top to bottom, `beside:` lines next to the chain unit, `short run:` lines only when
  the cycle has room. Follow it; a change to it is made by launching the planner again. It left
  open whether `UserDefaults`, `FileManager`, `Bundle`, `JSONSerialization`, `Timer` and
  `URLSession` count toward M4's top 95% (a question for the planner, item 35 (c)).
- The merge queue cherry-picks every commit of an id: a unit restored by revert-of-revert whose
  original commit no longer applies to main is refused as a conflict. Then save its net diff,
  `harness/item revert <id>` in the shard, commit the diff once under `<id>-2`, request that
  (cycle 59, `M4/planner-role-2`).
- `area-loop` on a baseline area can end `lost` at `probe-review` when the probe author reports
  `fixed` below the findings it did answer (`Foundation/NSArray`, twice in cycle 59): launch it
  again; the commits stay in the shard.
- The target has the module `Dispatch` (the Linux overlay, main `791f8d61`); `Foundation` does
  not re-export it yet (that is `Foundation/Threading`'s). `NSDictionary`, `NSMutableDictionary`
  and `NSEnumerator` are carried on the target (main `752327d4`), not listed.
- `conformance/TARGET_AREAS.txt` lists `Foundation/RunLoop`, `NSNumber`, `NSError` and
  `NSString`; `Foundation/Threading`, `NSCoding`, `NSDictionary` and `NSArray` are merged
  baseline areas. The order of the Foundation lines is ADR-0057. The carrier tasks and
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
- ADR-0056 holds: the probe host runs with `SWIFT_DETERMINISTIC_HASHING=1` (main `05b5f9f9`);
  one holdout line of `Foundation/NSDictionary` was retracted. `harness/merge-request
  --retract-chance-passes <adr>` exists, but no workflow passes it: cycle 58 ran burndown from a
  scratch copy that added it for that one unit. `M4/seed-sensitivity-sweep` is open (non-gating).
- ADR-0055 carried, unlisted areas: `Foundation/NotificationCenter` (sources, main `db4db48b`).
- M4 ran beside M3 and first (item 30; amended by item 38 from cycle 62): the supervisor takes the lines of `## M4` top to
  bottom itself; `tools/next-work --record <id> ok|fail` works for a line of `## M4`.
  Run it in the root worktree, never in the shard. `Foundation/NSAttributedString` has one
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

1. `M4/helpers-without-waiting` (critical `task-loop`, item 37): first and alone in shard-0; the full check of step 4 runs
   beside it (due: `tools/conform` changed in cycle 61).
2. Then the open lines of `## M3` in order (item 38): `Combine/Protocols` (`area-loop`, R64 regeneration), then
   `Combine/Buffering`, one Combine area at a time; the carried tasks wait for the planner's sort at M3's completion check.
3. `Foundation/Threading` (`area-loop`, critical) again beside them only in a slot they cannot use (it edits
   `api-docs/Foundation.json` and `conformance/quarantine.txt`, so never beside a Combine area-loop): it continues from
   its shard-0 commits.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 61, record not final (input / cache creation / cache read / output):
- supervisor, claude-opus-5-5: 154 / 703.3k / 9.50M / 26.3k
- nashi-fixer-critical, claude-opus-5-5: 194 / 342.0k / 6.79M / 65.1k
- nashi-helper-critical, claude-opus-5-5: 236 / 809.1k / 4.04M / 38.8k
- nashi-implementer-critical, claude-opus-5-5: 564 / 1.66M / 37.29M / 176.1k
- nashi-probe-author, claude-opus-5-5: 200 / 425.5k / 8.10M / 84.0k
- nashi-reviewer, claude-fable-5-2: 154 / 594.6k / 6.01M / 103.7k
- nashi-spec-author, claude-fable-5-2: 118 / 232.1k / 8.70M / 77.3k

## Recently completed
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
