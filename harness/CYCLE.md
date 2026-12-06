# One supervisor cycle — concrete procedure

This is the how-to for PROMPT.md §4.2. The session that runs a cycle is the supervisor (Opus 5.5 from cycle 55, PROMPT_AMENDMENTS item 34).
All state is in files; nothing is remembered between cycles. Launch agents only through the named
workflows (their roles fix the models); never use built-in agent types. The one agent launched
outside a workflow is the planner, the agent type `nashi-planner`, whose definition fixes it on
Fable 5.2 (PROMPT_AMENDMENTS item 35): it writes only `BACKLOG.md` and `DECISIONS.md` in the root
worktree, and its answer lists what it wrote.

The planner is asked first (PROMPT_AMENDMENTS item 35 (c), which amends item 34 (c)): a question of
PROMPT.md §2, or a row of PROMPT.md §3 that would change a rule, is never decided by the supervisor
alone and never written to `NOTES_FOR_HUMAN.md` before the planner has been launched with it. The
planner settles it in an ADR, and the supervisor follows that ADR; the question goes to
`NOTES_FOR_HUMAN.md` only when the planner answers that it is the human's to decide or that it
cannot settle it, with the planner's reason. Wherever a step below says to decide by PROMPT.md §3
or to note a question in `NOTES_FOR_HUMAN.md`, this holds for such a question. Decisions inside the
rules as they are read (ordering work, recording results, relaunching a unit) stay the
supervisor's. Adjudication between two reviewers who disagree stays with `nashi-adjudicator`,
which the workflows launch; the planner is not asked about it.

1. Read `PROMPT.md` in full, `PROMPT_AMENDMENTS.md`, `PROGRESS.md`.
2. `tools/stop-check`. Exit code 10 means a stop condition holds: follow the stop row of PROMPT.md §3
   (start nothing new, merge what has passed, write the resume procedure in `PROGRESS.md` and the stop
   report in `NOTES_FOR_HUMAN.md`), then end with `harness/cycle-done <n> --stopped`.
3. Once a day (compare `Last preflight:` in `PROGRESS.md`): `tools/preflight`. Record failures in
   `NOTES_FOR_HUMAN.md`. If the oracle has been unreachable for 24 hours
   (`harness/state/oracle-unreachable-since`), note that too and keep working on what needs no oracle.
4. `make check` on main, the one full run of the cycle (a unit is otherwise judged for what its paths
   can reach, and this run is what catches the rest). Do not wait for it: start it in the background
   and go on with steps 5 and 6 while it runs, since every commit on main was already judged by the
   merge queue or is a state file. Skip it altogether when main differs from the commit of the last
   full pass (`harness/state/full-check-pass`, which holds that commit) only in the state files of
   step 10; after a pass, write `git rev-parse main` there. When it reports a failure, launch nothing
   further, let the workflows in flight finish, and then handle it as below.
   How often the full run is needed is decided by a count, not by judgment (PROMPT_AMENDMENTS items
   26 and 32). After every full run append one line to `harness/full-check.jsonl`:
   `{"cycle": n, "commit": "<main>", "result": "pass"|"fail", "narrowed_merges": k, "missed": true|false}`,
   where `narrowed_merges` is the number of units merged since the previous full run under a scope
   other than `full`, and `missed` is true when the run failed on something one of those narrowed
   runs should have caught (not a collision, a flake, or a machinery fault; say which in an ADR).
   - Every fourth cycle (the state from cycle 49 on, by the human's decision of 2026-12-01, item 32):
     run it when the last line of `harness/full-check.jsonl` is of cycle n-4 or earlier, and always
     at a milestone completion (step 9) and in the cycle after any commit that changes a judge
     (`Makefile`, `tools/check-scope`, `tools/conform`, `harness/merge-request`). In any other cycle
     skip step 4 and write no line.
   - A line with `missed: true` returns the full run to every cycle and starts the count again;
     queue a critical task that makes `tools/check-scope` reach what was missed. From then on the
     full run stays every cycle until the consecutive lines since the last line that has
     `missed: true` or `result: "fail"` are all `pass` with `missed: false`, number at least 8, and
     together count at least 20 narrowed merges (the lines before that miss or failure do not
     count, and there is no window of eight); then it is every fourth cycle again.
   On a failure:
   - If the failure is `tools/usage-log --verify`: a role ran on the wrong model. Do not launch a
     workflow. Revert what that cycle merged (`git revert`, by explicit commits), write an ADR and a
     note in `NOTES_FOR_HUMAN.md`, then `tools/usage-log --cycle <n> --discarded ADR-<nnnn>`.
   - Otherwise repairing it is the only work of this cycle: launch `burndown` (or `compile-fix` for
     build errors) with the failures grouped by root cause, `critical: true`, `reviewers: 1`.
5. `harness/shards init && harness/shards sync`, then `tools/next-work`. It prints
   `{milestone, concurrency, items: [{kind, id, module, workflow, paths, description, critical, reviewers, sampled, trial, fails, advice}]}`.
   - `advice: change-approach` — tell the workflow which approach failed and to take a different one.
   - `advice: known-gap` — write the gap in `docs/known-gaps.md`, tick the item, redesign dependents.
   - An item that was moved to the end by repeated failure gets a note in `docs/stuck/<id>.md`.
6. Launch the workflow named by each item, by name, with at most `concurrency.agents` items in flight:
   - `area-loop`: `{milestone, shardDir, items: [{id, module, critical, reviewers, sampled, baseline}]}`
     (`baseline` exactly as `tools/next-work` prints it, a boolean: PROMPT_AMENDMENTS item 24. A merged
     baseline area returns `failingPublicProbes`: list them in `docs/known-gaps.md` and queue them under
     the milestone that gives the module its target. Right after its oracle stage the run measures the
     gap between the public and holdout pass rates with the comparator and has the probe author draw
     the holdout again when it is over the 10 points of the gate, at most twice; its results carry
     `holdoutRedraws`, and a gap that stays is the status `holdout-gap` of step 7: ADR-0043.)
   - `task-loop`: `{milestone, shardDir, items: [{id, module, description, paths, critical, reviewers}]}`
   - `burndown`: `{milestone, shardDir, groups: [{id, module, area, probes, hint, critical, reviewers}]}`
   - `compile-fix`: `{milestone, shardDir, id, critical, reviewers, files: [{file, errors}]}`
   - `fuzz-loop`: `{milestone, shardDir, id, module, seedStart, seedEnd, critical, reviewers}`
   - `app-bringup`: `{milestone, shardDir, apps: [name]}`
   - `rule-amend`: `{milestone, shardDir, id, findingsLog: "<absolute path of harness/review-findings.jsonl>"}`
   `shardDir` is the output of `harness/shards path <n>`. Ids contain only letters, digits, and `_ . / + -`.
   Items sharing a shard must not overlap in files and must not depend on each other's unmerged work.
   A new workflow or a new milestone starts with a trial run on 3 small items (§4.6; one reviewer, PROMPT_AMENDMENTS item 23):
   mark those BACKLOG lines `trial`, read the findings, amend `RULEBOOK.md` and the workflow prompts,
   and only then roll out. Trial output may be thrown away.
7. When a workflow returns, verify before recording (§4.2 step 5): `git log main` shows the unit's
   commits, `harness/state/merge-log.jsonl` shows the merge, and `make check` passes on main. The
   merge queue ran `make check` on the merged tree: when the item's merge-log line has `merged: true`
   and its `main` is the commit main is at, that run is the check, and it is not repeated on main for
   the same commit; run it again only after a commit the merge queue did not judge. Then per item:
   - `queued` (PROMPT_AMENDMENTS item 37 (a)): the unit passed review and is a request of
     `harness/merge-daemon`, which runs `harness/merge-request` for each request in order; the result
     names it in `requestId`. Record nothing yet and do not launch the item again while the request
     is open. Keep the result's other fields (findings, `outOfScope`, `failingPublicProbes`, `rules`,
     `regenerate`) with the id: they are recorded as below once the merge is decided. Read the
     daemon's result with `harness/merge-daemon --result <requestId>` (the file
     `harness/state/merge-results/<requestId>.json`; exit status 3 while there is none). Its
     `status` is `merged`, `sendback`, `refused`, or `lost`, read exactly as the bullets below read
     a workflow result with that status: a `sendback` was reverted in the shard by the daemon and
     carries `reverted` and `revertProblem` as a workflow's does, a `refused` one has `stage: merge`
     and the reason merge-request printed, and a `lost` one is a failure of the machinery (no
     result printed, a report that contradicts itself) that leaves the unit's commits in the shard,
     to be submitted again with `harness/merge-request --json` in the shard once its `reason` is
     cleared. A request queued with `after` (the regression cases of a `fuzz-loop` run, queued
     after the requests of its groups) is judged only when the result of each of those requests is
     `merged`; otherwise its result has the status `groups-unmerged`, naming them in `unmerged`, and
     is read as the `fuzz-loop` status of that name below. While the result is missing, `harness/merge-daemon --status` says whether a daemon
     runs and which requests are pending: when the request is pending and no daemon runs, start one
     with `harness/merge-daemon` in the background from the root worktree; at the end of the cycle
     write every open request id with its item under in-progress work in `PROGRESS.md`, so that the
     next cycle reads its result first. Never run `harness/merge-request` yourself for a unit that
     has an open request.
   - `merged`: `tools/next-work --record <id> ok`.
   - `sendback` (judged and failed): `tools/next-work --record <id> fail`, and add the flag `sendback`
     to the BACKLOG line (it still has one reviewer, PROMPT_AMENDMENTS item 23). If the reason is that critical-path files
     were touched, add the flag `critical` instead. The implementer is told only the area name.
     The workflow, or for a queued unit the merge daemon, reverted the unit in the shard and the
     result says how that went. `reverted: true`:
     nothing more to do. `reverted: false`, or no `reverted` field at all: the revert is not known to
     have succeeded and the unit's commits may still be in the shard, where the next run would take
     them for its own. The failure is recorded all the same, but the item is not launched again
     until `harness/item revert <id>` has exited with status 0 in the shard. Follow the result's
     `revertProblem`: where it says so, run the command once; when the command exits with status 1
     and prints `could not revert`, running it again stops at the same commit, so first undo in the
     shard what blocks the commit it names and then run it again. A later commit of another unit
     on the same lines is undone with `harness/item revert <id of that unit>`, once no run of that
     unit is in flight, and never with a plain `git revert`: such a commit carries no `Item:`
     trailer, and `harness/merge-request` then refuses every unit whose commits touch its paths,
     this item's next run among them. The other unit was built on this unit's unmerged lines
     (RULEBOOK R40), and its work is now out of the shard as well: it is not submitted, nothing is
     recorded for it, and its item stays queued like a `lost` one. Uncommitted changes to the same
     files are committed by their unit first. If it has not exited with status 0 by the end of the cycle, write the id and the
     `revertProblem` under in-progress work in `PROGRESS.md`, so that the next cycle clears it
     before it launches the item.
   - `lost` or `waiting-for-oracle`: record nothing; the item stays queued. If the cause was a usage
     limit, see step 11. A `lost` result that carries `reverted` (a `rule-amend` run lost after it
     committed is reverted) is read as for a sendback: with `reverted: false` the item stays queued
     and uncounted, but it is not launched again until `harness/item revert <id>` has exited with
     status 0 in the shard, by the result's `revertProblem` (on `could not revert`, first undo what
     blocks the commit it names), and what the cycle could not clear goes into `PROGRESS.md` the
     same way. A `lost` result without the field was not reverted and needs none of this.
   - `refused` (`harness/merge-request` refused the unit without judging it; the result has
     `stage: merge`, and `harness/state/merge-log.jsonl` holds the refusal as a line with `status: lost`):
     record nothing with `tools/next-work`. It is not a failure (PROMPT_AMENDMENTS item 17) and it is
     never recorded as merged: an id is reused when a unit is queued again or regenerated, so commits
     on main that carry the id say nothing about this run. Running the workflow again does not clear
     a refusal, so act on the reason in the item's last merge-log line (ADR-0014):
     - `not judged (lost): no commits with the trailer "Item: <id>" between main and the shard HEAD`:
       the run left nothing to judge (nothing was committed, the trailer was wrong or outside the
       last paragraph of the message, or every commit of the unit was already on main). The BACKLOG
       line stays open and the workflow runs again in a later cycle.
     - any other reason: the cause lies outside the unit (another unit's uncommitted files on its
       paths, the root or merge-queue worktree, git, a judge that does not exist yet) and the
       reviewed commits are still in the shard. Do not launch the workflow again. When the cause is
       gone, run `harness/merge-request --json` in the shard with the `item`, `reviewers`, and
       `area` of that merge-log line, and record what it prints: `merged` as above; `sendback` as
       above, where no workflow has reverted the unit, so run `harness/item revert <id>` in the
       shard yourself and treat any exit status other than 0 as `reverted: false` there.
     - bound: when the item's last three merge-log lines all have `status: lost`, stop retrying it:
       write the three reasons in `docs/stuck/<id>.md` and a note in `NOTES_FOR_HUMAN.md`, and take
       other work until the cause named there is gone.
   - `oracle-refused` (`area-loop` only: `harness/oracle-request` answered with status 2, 3 or 4,
     which running again does not clear): record nothing with `tools/next-work`. It is not a failure
     and never recorded as merged, and the unit's commits stay in the shard. Read the result's
     `exitStatus`, `reason` and `detail`. Status 2: an entry among the area's probes is repaired by
     the probe author on the next run; anything else the detail names is put right in the shard
     first. Status 3: decide by PROMPT.md §7.2 item 6 and §3, write the ADR, and do not launch the
     item until `oracle/ORACLE_ENV.json` and the Mac agree. Status 4: launch again only once the
     cause the detail names is gone. Bound: three such results in a row with the same status for
     one item go to `docs/stuck/<id>.md` and a note in `NOTES_FOR_HUMAN.md`.
   - `holdout-gap` (`area-loop` only, a baseline area, ADR-0043: the comparator still puts the public
     and holdout pass rates more than 10 points apart after the probe author drew the holdout again
     as often as one run allows, or the author changed no probe): record nothing with
     `tools/next-work`. It is not a failure and never recorded as merged, the unit was not reviewed,
     and the unit's commits stay in the shard. Do not run `harness/merge-request` for it: the gate of
     PROMPT_AMENDMENTS item 24 is unchanged and would send the unit back. Launch the item again in a
     later cycle; the run continues from those commits, measures again, and draws again within the
     same bound. Edit no probe and move none between the sets yourself, and tell the workflow and
     the probe author nothing of the measure: never a rate, a result or a probe name. Bound: two
     such results in a row for one item go to `docs/stuck/<id>.md` and a note in
     `NOTES_FOR_HUMAN.md`; then decide by PROMPT.md §3 and write the ADR (the area as it is cut may
     have too few probes for a holdout of one in five to stand for it), and when the decision gives
     the unit up, run `harness/item revert <id>` in the shard before anything else is queued on its
     paths.
   - Review yield is no longer recorded: no unit has a second reviewer (PROMPT_AMENDMENTS item 23).
   - Append every finding as one JSON line `{"unit", "module", "kind", "mustFix", "problem"}` to
     `harness/review-findings.jsonl`; when a kind reaches 5 occurrences, launch `rule-amend`.
   - `rule-amend` result: for each id in `regenerate`, un-tick its BACKLOG line (or add a new line)
     with the flag `sendback` and the text `regenerate under <rule>`.
   - `app-bringup` result: add each returned area to `BACKLOG.md` as `- [ ] area <id> -- <references>
     references (<app>)`, ordered by references; add each `undocumented` symbol to `docs/known-gaps.md`.
   - `fuzz-loop` result: its status is that of the unit `<id>`, the regression cases; each entry of
     `groups` is recorded as a `burndown` result of its own (`<id>-<slug>`), a `queued` group by the
     daemon's result of its request. A `queued` run has every group queued and the regression
     cases queued after them; its daemon result is read with the statuses below. `clean` and `merged`:
     `tools/next-work --record <id> ok`. `cases-differ` and `sendback`: `--record <id> fail`; the
     same id runs again. `groups-unmerged` (from the workflow, or from the daemon when the request
     of a group did not merge): record nothing and do not launch the id again until the merge log
     shows every group merged (bring each to main as its own result says).
     `cases-unmerged`: record nothing, do not launch again; once the merge log shows every group
     of the earlier results merged, run `harness/merge-request --json --item <id> --reviewers 1`
     in the shard and record what it prints. `fuzz-failed`: not a failure; launch again only when
     the cause in `detail` is gone. `not-reproduced`: record nothing, note the cases in
     `docs/known-gaps.md`, and look in the shard for commits of the unit an earlier run left.
     `lost`, `refused`, `waiting-for-oracle`: as above.
   - `fuzz-loop` result with `simulatorCrashes`: add `- [ ] task <Module>/fuzz-exclusions
     paths=fuzz/<Module>/Generator.swift -- exclude <inputs>` to `BACKLOG.md`.
8. If a model is unavailable or was replaced, stop that work, do not adopt its output, and write it in
   `NOTES_FOR_HUMAN.md` (§4.4.1). `harness/cycle-done` prints a warning when the cycle's usage record
   violates the table; the next cycle's step 4 then handles it.
9. Milestone bookkeeping (§9, PROMPT_AMENDMENTS item 35 (b)): when the completion conditions seem to
   hold or the plateau rule seems to apply, launch the planner (`nashi-planner`, Fable 5.2). It
   (1) checks the completion conditions on main against PROMPT.md §9.1 and writes the ADR that
   records the completion (date, excerpt of `STATUS.json`, what is unmet), or says why the
   conditions do not hold, in which case the milestone is not complete and nothing below is done;
   (2) decomposes the next milestone into `BACKLOG.md` under its `## M<n>` heading (its areas, their
   order, critical flags, dependencies, and the three trial lines) and writes an ADR that explains
   the decomposition; (3) after the trial run, launched again, reads its findings and queues in
   `BACKLOG.md`, each as a task, what `RULEBOOK.md`, the prompts, or the workflows should change.
   Record in `PROGRESS.md` what the planner wrote (the ADR numbers and the `BACKLOG.md` lines, as its
   answer lists them) and do not rewrite it: a change to what the planner wrote is made only by
   launching the planner again. Then update `PROGRESS.md` (`Current milestone:` and `Completed
   milestones:` lines), run `tools/readme-status`, and update `README.md`. On milestone completion
   the rows of §3 about newer runtimes, toolchains, and models are checked too; one that would
   change a rule goes to the planner as above.
10. Update `PROGRESS.md` (in-progress work, the next three things, recent completions) and commit the
    state files that changed, by explicit path: `PROGRESS.md BACKLOG.md DECISIONS.md NOTES_FOR_HUMAN.md
    README.md docs/known-gaps.md harness/usage.jsonl harness/attempts.json harness/review-yield.jsonl
    harness/review-findings.jsonl harness/full-check.jsonl harness/concurrency.json harness/started_at`.
    The record of the cycle in `PROGRESS.md` holds the tokens per role of the cycle that is ending
    (PROMPT_AMENDMENTS item 29 (c)): once every workflow of the cycle has returned, run
    `tools/usage-log --cycle <n> --incomplete` and then `tools/usage-log --roles <n>`, and put the
    lines the second command prints under the heading `## Tokens per role` of `PROGRESS.md`, in the
    place of the previous cycle's, exactly as printed. They count the cycle up to that moment (`record not
    final`); step 11 writes the final line of the cycle in `harness/usage.jsonl`. When the first
    command exits with status 3, the transcripts could not be read and the summary says `missing`
    with the reason: put that line in as it is, never a number of your own, and write the reason in
    `NOTES_FOR_HUMAN.md`. Any other failing status of either command: put in no summary and note
    what the command printed.
    Before that commit, keep the state files to what is live (PROMPT_AMENDMENTS item 25): run
    `tools/state-budget`, and prune every file it names; on milestone completion (step 9) prune all of
    them whatever their size. What is pruned is deleted: git history keeps it (`git log -p -- <file>`),
    and there is no archive directory.
    - `BACKLOG.md`: delete the sections of completed milestones and the `[x]` lines of the current one.
      First carry every still-open line of an older section to the section it now belongs to.
    - `PROGRESS.md`: keep the five newest lines of `Recently completed`; delete the rest. `In progress`
      and `Next three things` describe only the present; delete what no longer holds. `Tokens per role`
      holds the summary of one cycle, the one that is ending.
    - `docs/known-gaps.md`: delete entries that no longer hold (the gap is implemented, the probe passes,
      the harness defect is fixed), after checking each on main. Never drop one that still holds.
    - `DECISIONS.md`: delete the ADRs of milestones before the previous one, leaving for each its heading
      line and one sentence that states the decision; an ADR a rule or amendment cites stays whole.
    - `harness/review-findings.jsonl`: delete the lines of units merged before the previous milestone, and
      of kinds that already have a RULEBOOK rule.
    - `NOTES_FOR_HUMAN.md`: delete only notes about something since resolved; a note the human still has
      to act on stays.
    Never prune `RULEBOOK.md`, `PROMPT_AMENDMENTS.md`, `conformance/PASSING.txt`, or a merge log this way.
11. Last action: `harness/cycle-done <n>` (it also pushes `main` to `origin/main`; so does every merge). Add `--limit-wait <seconds>` with the time this session
    spent stopped waiting for a usage limit, and `--sleep-until <epoch>` when both models are at their
    limit and the reset time is known. Never substitute another model for a role that is waiting.

Keep a cycle to 1–3 workflow runs so that it ends before the context fills.
