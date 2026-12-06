# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-06
Last updated: 2026-12-06 (cycle 62, closed)

## In progress

- CYCLE 63 STARTS WITH M3'S COMPLETION CHECK (item 38 (b), (c); `harness/CYCLE.md` step 9): every area line of `## M3`
  is ticked (`Combine/Protocols` and `Combine/Buffering` merged in cycle 62). Launch the planner (`nashi-planner`): it
  checks §9.1 M3 on main (`Combine/FoundationIntegration`, M3 scope, sits in `## M4` waiting for Foundation areas: the
  planner says whether M3 waits for it), sorts the four carried M1/M2 tasks (keep under `## M3` or move to `## M4`) and
  records it in the completion ADR; then `M3/retrospective`, then the compaction of the state files.
- The full check is due in cycle 63 (`harness/merge-request` changed in cycle 62, main `6a0598eb`); it is also the
  check of step 9.
- Merges now go through `harness/merge-daemon` (item 37, main `e2e3a51e`): workflows return `queued` with a `requestId`;
  read `harness/merge-daemon --result <id>` (exit 3 while none) and record by `harness/CYCLE.md` step 7. No request is
  open at the close of cycle 62 (000001 and 000002 merged).
- Item 37 (g), cycles 63 and 64 still to report: helper tokens (both roles: cache read, new input, output) against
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
  every Foundation area touch `api-docs/Foundation.json`: never beside one another. An implementing unit adds its own
  line; its merge is judged by the queue's full `make check` (about 75 minutes); it is launched `critical: true` when it
  reaches `Sources/Foundation/Bridge/`. Before it is launched, read which types of other areas its public probes name
  (ADR-0050 (e)).
- `Foundation/NotificationCenter` was sent back once (ADR-0050) and waits for NSString, Threading and NSCoding on the
  target; its five commits (`4b004efc` to `e70cb15e`) lie in shard-0 under five reverts (`5a1c12d5` to `7a1e8ee3`).
  `Foundation/NSAttributedString` has one failure and the flag `sendback`.
- ADR-0056: the probe host runs with `SWIFT_DETERMINISTIC_HASHING=1`; `harness/merge-request --retract-chance-passes
  <adr>` exists but no workflow passes it.
- The oracle stage of `area-loop` commits its area's lines of `conformance/quarantine.txt`: run one area at a time.
  Never edit the list.
- State files are over their budgets (`tools/state-budget`): they are pruned at M3's completion (cycle 63).
- The shared toolchain tree is built from main's patches (Swift 6.4.3); do not start two `toolchain/build` jobs during
  one `make check`. Runtime: objc4-951.7, aarch64 only. The 20 target-app clones exist only under `shard-0/apps/`.
- A commit on main while the merge queue judges makes its fast-forward fail (`refused`): commit state only when no
  request is open at the daemon.
- A Fable usage limit stops only the reviewer (`lost` at `review`; resume the run). `API Error: Output blocked by
  content filtering policy` ends a run `lost`; `resumeFromRunId` goes on. simctl's "Unable to establish FIFO" has spent
  three launches: read the job's log first. A cycle killed at 12 hours leaves no record: read the merge log, the
  daemon's results and the run's `journal.jsonl`.
- The pretool hook rejects a Bash command whose program comes from a variable, and one that names a judge output
  (`STATUS.json`, `PASSING.txt`) and opens or writes a file.

## Next three things

1. The planner's M3 completion check (step 9, item 38), with the full check of step 4 beside it; then `M3/retrospective`
   and the compaction of the state files if the planner records M3 complete.
2. If M3 is not complete: the lines the planner keeps under `## M3`, in order.
3. Then `## M4` by ADR-0057: `Foundation/Threading` (`area-loop`, critical) continues from its shard-0 commits.

## How to resume

In tmux, at the repository root: `tmux new-window -d -n nashi-supervisor harness/supervisor`.
The loop starts cycle N+1 in a new window `nashi-cycle-<N+1>`. The per-cycle procedure is `harness/CYCLE.md`.
To stop, set `STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` in `~/.nashi.env`; to stop at once,
kill the `nashi-supervisor` window.

## Tokens per role

Tokens per role, cycle 62, record not final (input / cache creation / cache read / output):
- supervisor, claude-opus-5-5: 130 / 984.7k / 7.17M / 17.8k
- nashi-fixer, claude-opus-5-5: 134 / 272.7k / 4.92M / 33.9k
- nashi-fixer-critical, claude-opus-5-5: 132 / 192.6k / 9.41M / 40.5k
- nashi-helper, claude-sonnet-5-5: 76 / 662.9k / 616.3k / 7.3k
- nashi-helper-critical, claude-opus-5-5: 20 / 111.1k / 252.6k / 2.8k
- nashi-implementer, claude-opus-5-5: 184 / 273.4k / 6.51M / 36.6k
- nashi-implementer-critical, claude-opus-5-5: 484 / 648.6k / 51.51M / 200.3k
- nashi-probe-author, claude-opus-5-5: 276 / 603.8k / 10.22M / 111.7k
- nashi-reviewer, claude-fable-5-2: 108 / 529.4k / 5.32M / 67.5k
- nashi-spec-author, claude-fable-5-2: 84 / 217.9k / 3.13M / 46.5k

## Recently completed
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
