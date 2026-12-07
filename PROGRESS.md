# PROGRESS

Current milestone: M3 (Combine)
Completed milestones: M0, M1, M2
Last preflight: 2026-12-06
Last updated: 2026-12-06 (cycle 63, STOPPED by the human for a machine migration)

## In progress

- STOPPED at cycle 63 by the human's instruction (machine migration); stop report in `NOTES_FOR_HUMAN.md`. Resume as
  "How to resume" below says. Nothing was in flight at the stop: both workflows were stopped, no merge request is open,
  and every daemon was stopped (they start again on demand).
- M3 is NOT complete (planner, ADR-0058): `Combine/fuzz-8` (fuzz-loop, seeds 0 to 99999, `critical: false`, first
  under `## M3`) must run clean on main, then `M3/retrospective`, then the planner again for the completion record (give
  it the full `make check` result, `tools/api-coverage Combine --complete`, and the §3 rows on runtime, toolchain and
  models); no Combine source may change between the clean run and that record. The four carried M1/M2 tasks are now
  `beside:` lines of `## M4`. `fuzz-8` was stopped with the Linux side near seed 78,000; it committed nothing; relaunch
  it whole (the oracle side is cached).
- `Foundation/Threading` (area-loop, critical): run 2 and run 3 ended `oracle-refused` (status 4); the causes were
  cleared in shard-0 (`4e78c004`, discard of five quarantined probes; `bd2272c4`, five probes returned to their goldened
  source by ADR-0059). Run 4 was stopped at review; its commits (`dd4a9e23` to `0985b5fb`) stay in shard-0 and the next
  run continues from them. The BACKLOG line says what its probe author must do. Until
  `M4/oracle-quarantines-changed-probe` merges, a probe that has a golden is not edited where its runs may disagree.
- The full check is due at the next cycle: cycle 63's run was stopped before it ended and wrote no line; it is
  also the check of M3's completion.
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
- State files are over their budgets (`tools/state-budget`): they are pruned at M3's completion.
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

1. `Combine/fuzz-8` (fuzz-loop) beside `Foundation/Threading` (area-loop, critical, continues from shard-0), with the
   full check of step 4.
2. After a clean `fuzz-8`: `M3/retrospective` (task-loop, critical), then the planner's M3 completion record, then the
   compaction of the state files.
3. Then `## M4` by ADR-0057, `M4/oracle-quarantines-changed-probe` as a `beside:` line.

## How to resume

After the migration, check that `.worktrees/shard-0` came along with its commits (HEAD `0985b5fb` or later, clean tree),
that `~/.nashi.env` holds no stop condition the human did not mean, then start the loop. The next cycle is 64.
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
