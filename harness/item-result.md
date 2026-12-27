<!-- SPDX-License-Identifier: Apache-2.0 -->
# Item flow result, version 1

`harness/run-flow` prints the result of `area` or `fix` as one JSON object
on one line and writes it to the run's `result.json`. The strings `item`
and `branch` identify the backlog ID and its item branch. The string
`reason` gives the commit on success or explains why the run stopped.
An optional `forPlanner` object goes to the planner's inbox.
`forPlanner.interfaceDifferences` names units of the Nashi target that a landing
of the run made again with another interface than recorded
([target-reuse.md](target-reuse.md)), a defect of the harness.
Its `observationErrors` array carries any [failure-origin](failure-origin.md)
recording diagnostics in landing attempt order, regardless of the final status.
Its `unobservedVarying` array gives the unit and reason for each varying
unit for which failure origin could not prepare a ledger row.
When an implementer Work step ends the run with an exception, `step_id`
identifies the step for the [dispatcher event journal](dispatch-journal.md).

`tools/dispatch` matches `item` to the run and records its `status` as follows.

- `landed` closes the backlog line.
- `stuck` parks the branch and marks the line stuck, except that a reason
  starting with `root-dirty` follows the missing-result rule below. A landing
  ends so only after waiting an hour in all for a clean root
  ([landing result](land-result.md#a-dirty-root)).
  If a landing check failed during the run, `forPlanner.checkOutput` gives
  the absolute path of the saved, redacted judge transcript. The run's
  `*.judge.out` retains the transcript in `runs/<slug>/` until archival.
  The planner path points to a read-only copy in `harness/state/task-inputs/`
  and remains valid after the dispatcher archives the run directory.
- `waiting-for-oracle` parks the branch for an hour.
- `blocked` parks the branch for an hour, leaves the line `[ ]` and keeps
  the missing-result count unchanged. For landing check failures the planner
  receives `forPlanner.failures` with the redacted `main` and `varying` arrays from
  [failure origin](failure-origin.md). After retries, varying units from
  the run appear once each. If the result names only varying failures,
  the dispatcher checks the hold each tick after flaky-list sync, including
  the tick that records the result. Each entry in the top-level
  `varyingBases` array gives the main merge base of the landing where the
  corresponding unit in `forPlanner.failures.varying` last varied. The
  hold ends early when every unit is listed or its repair landed after
  that unit's recorded base. Other planner fields are preserved.
  A landing judge that exits unable on both the first attempt and its
  retry also ends `blocked`, with the judge command, status and printed
  diagnostic in `reason` (see [landing results](land-result.md)).
  A rebase error during Start or from either landing command also ends `blocked` for
  `git-lock`, `rebase-in-progress` or `merge-driver`, as defined in
  [landing results](land-result.md). The planner receives the command's
  bounded, redacted diagnostic in `forPlanner.reason`. Every other
  rebase error ends `stuck` with the diagnostic in `reason`.
- `conflict-limit` means the run reached four rebases requiring owners
  across Start, pre-landing lints and landing (ADR-0105). A rebase whose
  every conflict was in [record files](land-result.md#a-passed-check-kept-through-a-conflict-in-record-files)
  is not one of the four; ten of those in one run end it the same way
  (ADR-0340). A rebase whose conflict was
  [found while the check ran](land-result.md#a-conflict-found-while-the-check-runs)
  counts toward neither; ten of those in one run end it too (ADR-0346).
  The dispatcher parks the branch, records `requeued` and leaves
  the backlog line and missing-result count unchanged. The next run can
  start after the normal retry hold with a fresh conflict count.

## App and fuzz command results

An app command that passes on an unchanged, current branch completes at
Work. A failing app command goes to the implementer with its output.
When an app or fuzz item goes through Land, the landing command runs the
item command on the actual commit being merged, after the ordinary check
passes ([landing results](land-result.md)). The command's exit status and
output replace the earlier Work result. Exit zero ends the item landed.
Any other exit leaves the merged work on main, ends the item stuck and
sends the exit status, output tail and merged commit to the planner. Its
backlog line remains, so dependent items still wait.

## Fuzz results

A fuzz item uses the run and minimizer reports in [the differential fuzzer
contract](../fuzz/minimize/README.md). A run reporting zero diffs on a branch with no changes against main
ends at Work. The flow removes the worktree and item branch and returns
`landed` with the command result so the dispatcher closes the backlog line. For a
run with diffs, Work reads the diff paths in report order
and invokes the minimizer once per path, stopping after ten regression files
are written or the list is exhausted. A case that no longer differs does not
count toward the limit. The flow commits the reported regression paths before
handing them to the implementer and judges the resulting source repair with
`tools/conform --regressions --modules <Module>`. Once the regression cases pass,
Work repeats the same fuzz command over its entire seed range, setting
`NASHI_FUZZ_RECHECK_DIFFS=1` so cached batches with diffs are judged anew, and repairs any
remaining differences. Work completes and proceeds to Review and Land only
after the command reports zero diffs or the remaining differences repeatedly
fail to reproduce in the minimizer on a branch with changes. A kept branch
with repairs also proceeds to Review and Land when the run is clean.

A fuzz summary adds `forPlanner.fuzz` with `module`, `cases`, `diffs`,
`minimized` and `passed`. The counts are integers. `passed` is a boolean
after a regression verdict and null before a verdict or for a run without
diffs. The summary and `forPlanner.exit` describe the latest fuzz command.
The Work checkpoint retains the zero-diff summary and exit status 0 along
with the command result for a resumed landing. A repeated stale difference
on a branch with changes retains the failing command result without the
fuzz summary. Landing replaces the command result and drops any earlier
fuzz summary if the final command fails.

## Flow startup (ADR-0168)

The driver eagerly loads the flow modules and their dependencies before it
writes the run's `pid` or starts a step. A load failure produces `blocked`
with a diagnostic. The driver augments the dispatcher's `meta.json` with
`flowCommit`, the full main commit at load time, and logs it on the first
line. A null commit means the driver could not resolve main. Direct runs
initially write metadata with only this field. They add the start phase and
reason once selected. The dispatcher tracks only entries
with a registered item ID.

Dispatcher-started area and fix runs also record `reaper`, the PID of
a dedicated Linux child subreaper. The existing `pid` remains the flow
process ID for checkpoints. The reaper stays alive until the flow and
all its item-owned descendants have exited and been reaped, including
processes that changed sessions or process groups. While the flow runs,
it also collects each adopted process soon after that process ends, so
ended processes do not pile up. The shared root oracle
daemon continues to serve the queue independently of the item
([oracle/README.md](../oracle/README.md#one-queue)). Cancellation signals the reaper
and waits for cleanup before parking the item. Stopping or replacing the
dispatcher leaves the reaper running with its item.

The flow functions and their embedded schemas, prompts and lists stay in
memory for the run. The driver also loads `checkout_env.py`,
`holdout_names.py` and `rebase_owners.py` at startup. Step output, run state and inputs from the
item worktree are read as needed.

The driver still executes commands such as `harness/land`,
`harness/preland-lints`, `harness/failure-origin` and `harness/agent-run`
from the live root checkout. The area and fix flows run
`tools/conform --goldens` from the item worktree. The existing versioned
contracts govern the results these processes return.

## Run limits (ADR-0237)

The area and fix flows share these environment settings. Each accepts a
positive decimal integer.

| Variable | Default | Counts |
| --- | ---: | --- |
| `NASHI_FLOW_REVIEW_LIMIT` | 25 | Entries into Review |
| `NASHI_FLOW_SPEC_AND_PROBES_LIMIT` | 50 | Entries into Spec and probes, including the initial phase |
| `NASHI_FLOW_AGENT_LIMIT` | 200 | Agent launches by the flow, including retries |

Counts start fresh on each run and continue across the area flow's handoff
to fix. The run ends stuck before the entry or launch that reaches a limit.
The reason includes the latest review findings and owners' answers when
available, with holdout names withheld. An invalid setting blocks startup
with a diagnostic.

## Review rounds and the bound of the review

The reviewer's task gives the item's kind, the review round and whether the probe set is closed
(PROMPT.md §7.6). It is closed for a `fix` or `app` item, and for any item once its second review
round begins. The round counts the item's completed reviews over all its runs, plus one. The driver
keeps the count in `harness/state/reviews/<slug>.json`, an object with `version` (integer 1), `item`
and `rounds` (a positive integer), and removes it when the item starts without a kept branch. A
missing file means no completed review; any other unreadable content stops the run.

In a closed set a finding that holds `gaps` goes to no owner and is recorded in that file
([review findings](review-findings.md)). The probe author's tasks for review and implementer
findings say that the set is closed, those of a landing repair included. A check failure in the
same task is not a finding, and the bound does not cover it.

Where the set is closed, the reviewer's task and the probe author's task for findings also give the
number of public probes the branch holds beyond its merge base with `main`, and how many of them
were added since the item started with this goal. The flow reads no number from the goal. For the
second number the driver keeps `goals/<slug>.json` in the state directory, an object with
`version` (integer 1), `item`, `goal` (the digest of the goal text, as in
[review findings](review-findings.md)) and `probes` (the public probes beyond `main` when the item
started with that goal). It is written at Start, anew for a new branch or another goal; a kept
branch without a record starts from what it holds. A missing or unreadable record at a count stops
the run.

A finding that asks only for a recording, and shows no violation, crash, hang, lost data or wrong
result, is the reviewer's to route: to the probe author while the goal's count has places left,
and otherwise into the gaps file. The probe author answers with the probe, or that the count is used up.

## Findings that come back

An answered finding that comes back with nothing new is classed once, by the reviewer's
classification of disputes described below, whichever role raised it:

- the implementer's `raisedAgain` and the probe author's `alreadyAnswered` record a dispute
  unless the finding qualifies for its one additional round;
  in a closed set this also holds for a review finding the probe author answered before;
- a review that returns must-fix findings on the unchanged tree, a finding with `repeated` (after an
  earlier review of the run), and a goal finding with the exact problem text of one in the preceding
  review are classed at that review.

Review findings are classed at once, those the probe author answered before among them. A
`probe-only` finding is recorded as a dispute with its gaps entry and goes to no owner. The
dispute holds the classifier's `gap` statement and, for a finding not in probes, its place, never
the finding or an earlier exchange: a probe finding may quote the holdout (PROMPT.md §7.4). One of
the same problem text is dropped when it comes back marked `repeated`; without the mark something
new bears on it, and it goes to its owner as a new finding. Any other class, or no
class, ends the run `stuck` with the reason the repeat had: the unchanged tree with both reviews and
the owners' answers, the goal problem text, or the finding with the earlier exchange. A finding that
names a holdout probe is not classed: on the unchanged tree it ends the run as before, and no gaps
line tells that a finding named one.

## A finding declined for want of an allowance (ADR-0398)

The probe author's answer may hold `declinedForCount`, an array of objects with `number`, a
current finding number of its task, and `probes`, an integer of 0 or more: it refused that finding
only for want of an allowance of new probes, and understood the goal to give `probes` new ones. A
refusal for the matter itself is not listed. Any other shape or number makes the answer invalid. An
answer without the field marks nothing.

The flow reads two texts from the `main` branch, never from the item branch or a worktree: the goal
of the item's one line in `BACKLOG.md`, as `tools/next-work` reads it, and each ADR the goal cites
by number, its section of `DECISIONS.md` from `## ADR-<number>` to the next `## `. Every task of the
probe author for findings, and the area flow's first, gives the sentences of those ADRs that speak
of probes. A `main` that cannot be read, or that has no one line of the item, ends the run.

For a listed finding the flow keeps in memory the goal and the ADR texts the probe author was
given. A finding that names a holdout probe is not kept. When such a finding comes back and the goal
on main, or a cited ADR, differs from what was given (an ADR no longer there differs), it is new:

- the implementer's `raisedAgain` records no dispute; the finding and its reason go to the probe
  author as a new finding;
- when the probe author's `alreadyAnswered` names it, whether or not that would make a dispute, the
  flow asks the probe author again, with that finding as a new one;
- the reviewer's task lists such findings, and a must-fix finding without `gaps` that raises one
  holds its number in `declined`. It goes to the probe author and is not classed as come back. A
  number the task does not list makes the review invalid.

The new finding gets its own number, carries the text that changed, and comes with the counts of
probes. The probe author answers with the probe, or that the count is used up. The old number is
dropped, with every other number the same refusal was handed on to. A match that makes no dispute while no text has changed hands the refusal on to the new
number. If no text has changed, or the new finding comes back on the same texts, the rules of
"Findings that come back" hold.

## The overfit check before each Review (ADR-0355)

Before each entry into Review for a review of the diff (not for the classification of disputes), the
fix flow, which the area flow hands over to, runs `../../harness/overfit-check <item>` in the item
worktree. The script states its own answers: it judges the item's area only where
`conformance/TARGET_AREAS.txt` lists it and both sets have probes, as `make check` judges it, and
records nothing. It takes the build of kind `work` whenever the worktree has a tree of that kind, in
use as `.build/nashi-target` or beside it as `.build/nashi-target-work`
([build-kinds.md](build-kinds.md), "Trees"), and else the kind that is there: a landing that ended
early leaves in use a tree of kind `full` that its check had only begun. A marker or a tree that
cannot be read gives no answer, also the one beside. The check of the landing judges with `full`. An answer it cannot give, or one that does not parse, is
logged with its exit status and the run goes on.

When the area fails, the probe author gets the task of an overfit failure of a landing, under the
same bound of public probes for one run of the item, and its commits are held to the same limits
(they end the run as at a landing). The goldens of the area are then requested, the implementer is
told that new public probes are on the branch, and the check runs again before Review. A used up
bound, or an author that adds no probe, goes on to Review: the landing decides. Nothing the author
says is passed on, and no task of the implementer or the reviewer and no log says more than the
area's name.

## Rebase kept branches before the first build

`harness/item` also carries the ignored private directories of apps
([app-recordings.md](app-recordings.md), "Private scenarios").
After `harness/item start` and before the first build, both flows rebase a
kept branch that lacks main's tip using the [pre-landing rebase command](preland-lints.md).
A new branch or a kept branch containing main's tip skips this step.
The first build of an area or fix item is of the Work steps' kind
([build-kinds.md](build-kinds.md)).
Each attempt logs the branch tips and appends a `{before, after}` record to
`start_rebases` in the run's `meta.json`, with the item ID, flow, and process ID.
An aborted rebase keeps the original tip.

## Resolve rebase conflicts by path and owner

Start, pre-landing lints and landing use the same rebase procedure. A
replayed commit keeps the rebase target's `BACKLOG.md` entry. The rebase
removes the item's backlog change before continuing or routing any other
conflicts, even when Git applies the backlog change cleanly. A commit
emptied by this removal is dropped.

A pending conflict leaves Git paused. The flow reads the unmerged paths from
Git's index. It restores conflicted goldens and `conformance/PASSING.txt`,
`conformance/VARYING.txt` and `conformance/STATUS.json` from the rebase
target tree, including when the target has deleted the path. It asks the
remaining owners in this order, skipping empty groups.

1. The spec author owns `docs/spec/`, `api-docs/` and declarations from
   commits made by the spec author under `Sources/`.
2. The probe author owns `conformance/probes/`, `conformance/holdout/`
   and `conformance/regressions/`.
3. The implementer owns other `Sources/` changes, `ThirdParty/` and
   notices. In a `harness/` item the implementer also owns `harness/`,
   `tools/`, `.claude/`, `Makefile` and `Package.swift`.
4. The replayed commit's role owns other paths if present in the flow.
   The implementer handles commits without a role and unavailable roles,
   including paths assigned to the spec author in a fix flow.

Area items write their gaps in `docs/known-gaps/<Module>/<Area>.md` for
the affected area. An item may move that area's existing section whole
from `docs/known-gaps.md` into its area file. The append merge driver
handles the legacy `docs/known-gaps.md` before owner routing.
A protected path such as `PROMPT.md`,
`conformance/quarantine.txt` or a tool in a product item ends the run with
the path and the applicable restriction.

The commit hook reserves `Nashi-Role` and writes it from the agent session's
role. The flow uses Git's trailer parser on the replayed commit. For a legacy commit,
`Sources/` goes to the implementer if the item's current or archived run
records show finished Work, and to the spec author otherwise. A successful
implementer answer in ordinary Work sets `workFinished: true` in run
metadata. Successful Work steps in older run logs also count.

The flow supplies each role with its own paths, the replayed commit and
the path of a read-only main-side diff for those paths. The diff stays in a
snapshot for the duration of the rebase resolution, so its size does not
consume the worker's initial prompt. For a merge driver refusal, the flow
also supplies the kind, all diagnostics and three read-only files made
from index stages 1, 2 and 3 (base, current main side and replayed side).
A missing stage 1 is represented by a labelled empty file when both sides
added the path. The task tells the owner when the driver did not leave
markers. The owner writes the entire merged document. Both hooks scope
reads and writes to the assignment, with the diff and merge-side snapshots
available only for reading and removed after the resolution step. The flow
passes the assigned paths as a JSON array in
`NASHI_REBASE_PATHS` and the absolute snapshot paths as a JSON array in
`NASHI_REBASE_INPUTS`. The worker continues its session of this run when
available, leaves the resolution unstaged and answers with a summary or
`unmet`.

The flow invokes the driver's own reader on the resulting document. If
the reader rejects it or conflict markers remain, the flow asks the
owner once more with the diagnostic. A second invalid resolution, an
owner that cannot resolve, or a protected path aborts the rebase and
ends the run `stuck` for the planner. Reports name holdout areas down
to the area directory.

The flow checks for markers, stages the resolutions, verifies the index
has no unmerged paths, and continues the rebase. Later stops repeat the
same steps. A rebase requiring owners counts once regardless of the number
of stops: toward the ten of record files if every conflicted path of it is
one, else toward the four of ADR-0105. A landing report with `early` counts
toward the ten of conflicts found during the check instead. A Start conflict invalidates the
resume checkpoint, so area and baseline flows run Oracle. A Start rebase
that restores goldens also requests their areas. If a rebase during
pre-landing lints or landing restores judged files, the flow requests the
areas of the restored goldens and all areas it already requested in this
run, then checks the goldens. After a landing conflict the flow
runs the applicable Codex session checks and Review before retrying landing. Dirty and error reports retain their handling, and
Start and landing share the dirty history and conflict count.

## Flaky test quarantine (ADR-0162 and ADR-0163)

Every selected test runs. A unit-test or tool self-test command that exits
1 with named failing cases passes as quarantined when every case is listed
in `harness/flaky-tests.txt`. Lints, build, probes and hook tests are
protected. Main adds entries through the flaky loop, and only the named
repair item can remove one. Quarantined commands contribute no failure
units. [List and report format](check-signature.md#flaky-test-list).

## Repeated failures after repair by the check owner (ADR-0122)

For pre-landing lints, on the second occurrence the repair prompt
says the previous repair changed nothing of that failure. A third
consecutive occurrence ends the run `stuck`. A changed failure starts
a new streak. Goal findings have the separate stopping rule below.

- At [landing](land-result.md), each `item` unit goes to its owner.
  The run stops if a unit returns after its owner answered it.
  [Pre-landing lints](preland-lints.md) keep a separate history with
  the warning and third-occurrence rule. A pre-landing lint report
  repeats if it contains all units of the preceding failure or equals
  any set seen earlier for that judge.
- Units that failed on the main commit the landing was based on as well, and
  pass on main now, are [`repaired`](failure-origin.md#failures-main-has-repaired-since):
  a repair task names them as not the worker's. When no unit is left for the
  item and none that main still fails, the flow lands again on the new main
  without a worker, at most twice in a row; a third such failure ends the run
  `blocked` with `forPlanner.failures` holding an empty `main`, the `varying`
  units and the `repaired` ones. Any other landing result starts the count
  anew. A failure of a holdout probe that returns after its owner answered
  ends the run `stuck` only where its unit is not `repaired`. A unit that
  fails again after the new landing, with main unmoved, is the item's.
- Units that main lists as flaky are [`listed`](failure-origin.md#listed-units),
  and a repair task names them as not the worker's. When nothing but listed
  units failed, no worker is asked. Where the landing is `continuable`, the flow
  has `harness/land` [go on with that check](land-result.md#a-failed-check-that-is-continued),
  which counts toward nothing. Otherwise, and when it answers `anew`, the flow
  lands again at once, rebased, at most three times in a row. A fourth such failure ends the run
  `blocked`, not `stuck`, with `forPlanner.failures` holding empty `main` and
  `varying` arrays and the `listed` units. Any other landing result starts
  the count anew. When a worker leaves the patch-id of a failed landing
  unchanged and every `item` unit of that failure is listed by then, the flow
  lands again in the same way, which counts toward the same three. Where only
  some are listed, the repair task drops those.
- A landing with no `item` failure but a `main` or `varying` one consumes no
  attempt and leaves the history unchanged. Any `main` failure then ends the run `blocked`.
  After a landing with only `varying` failures, the flow retries without
  another worker. Before each new landing it rebases and runs pre-landing
  lints. After the quick lints it checks whether main newly listed a unit
  from the current streak and repeats the rebase and lints if needed.
  A landing reaches main only after a whole check passes.
  The run ends `blocked` if a varying unit already varied in an earlier
  landing of the run or if four consecutive landings fail with varying
  failures alone. The reason gives the bound reached and the varying
  units grouped by landing. A failure with no case or probe identifier
  counts as the same unit when its command and message match. Any other
  landing result resets the consecutive count. Listed failures have
  their own retry count. Failure origin records eligible varying units
  on each landing so the dispatcher can list them and queue repairs.
- If the implementer returns `unmet` in Work after a hook refusal
  recorded for that step, other than one of form alone
  ([dispatch-journal.md](dispatch-journal.md)), the flow asks once with the recorded rule
  message and the plain ways to read a file the role may read
  (ADR-0219). A second `unmet` stops the run with that answer and the
  recorded message, except for [an old base](#an-old-base-under-unmet-work).
- Otherwise, if the implementer returns `unmet` without `probeFindings`, the flow
  asks once in the same session whether a probe could settle the issue. If the second answer still has `unmet`
  without findings, the flow checks for [an old base](#an-old-base-under-unmet-work)
  and then applies [the unmet review rule](#unmet-work-and-open-goal-points-adr-0151-adr-0167-and-adr-0404).
  Findings go through the regular probe repair loop. An answered finding raised again still stops immediately.
- The flow compares nonempty `probeFindings` reports from Work as sets
  of finding strings across the run. As with lint failures, a report
  repeats if it contains the preceding set or matches any earlier set.
  The first repeat warns the probe author. A second consecutive repeat
  stops the run before another probe repair, even if the author returned
  no areas for the oracle.
- Editable `dirty` reports go to the implementer. Compare the exact
  path sets from Start and both landing commands, ignoring order.
- For each probe missing a golden, compare its [repair key](repair-sources.md).
  For an oracle result with exit 4 and a null top-level `error`, return every probe marked `error` to the
  probe author and retry its area. Give public probe ids and their detail,
  and give only the sealed result path for holdout probes or a diagnostic
  naming one. Repeat detection compares probe ids within the area's retry loop.
  A repeated probe error stops with its latest public diagnostic or sealed
  result path. An exit 4 result without probe errors or with a non-null top-level
  `error` in either the printed or the sealed result remains a run failure.
  For an exit 2 oracle refusal, compare the two committed probe trees of the
  refused area. After one unchanged repair the next probe author must
  change each named probe, discard it with `tools/conform --discard`
  where allowed, or explain why neither is possible.

Invalid command results, protected edits by an implementer, protected dirty
paths, dirty baseline items and `judge-changed` stop the run immediately.

Baseline items skip initial implementation and go straight to Review
after probe-only repairs. Explicit code findings, lint failures,
and check failures assigned to Work still go to the
implementer for repair, with instructions to leave `Sources/` alone.
Review runs again before landing.

## An old base under unmet work

When that second answer still has `unmet` without `probeFindings`, or `unmet`
remains after a hook rule's message, and the
branch lacks commits of main, the flow rebases the branch as
[Start does](#rebase-kept-branches-before-the-first-build), with the same
rebase records, dirty repairs, conflict owners and conflict limit. It then
asks the implementer once more in the same session, naming the remaining
points, the branch's new tip and main's tip. This happens at most once in a run.
If unmet remains, the same eligibility rule applies as on a current branch.

Uncommitted work is never set aside or overwritten by the rebase. The dirty
repair of this rebase asks the implementer to commit all of it and discard
nothing. An `unmet` in a repair that the rebase asks for does not end the
run, since the question after the rebase decides. A protected dirty path or
a dirty baseline item still ends the run as in Start. A rebase that restored
judged files requests the areas of the restored goldens and those this run
already requested, then checks the goldens, before the question. When the
rebase for an old base runs inside a Start rebase's repair, the areas are
left to Start, which requests them as after any Start conflict.

## Unmet work and open goal points (ADR-0151, ADR-0167 and ADR-0404)

`unmet` describes what the worker could not do of the work it was given.
What a later phase supplies is never `unmet`. After the probe question
and any old-base retry, remaining implementer unmet in Work goes to
Review for a fix or area with a committed diff, a clean worktree and a
passing Work build on the changed branch. Otherwise the run ends stuck
and keeps the branch. An unmet after a recorded hook refusal follows the
hook refusal path, and app and fuzz runs keep their existing stop.

The implementer gives one point per nonblank line and reuses its text on
retry. Review receives the numbered points and previous verdicts with the
ordinary diff and goal. Its answer includes an `unmetVerdicts` array with
one entry per undecided point. Each entry has `number`, `verdict` and
`reason`. An `open` verdict also gives `file`. A missing or duplicate
required verdict invalidates the answer. Verdicts stay outside the findings file.

An open verdict follows the conditions of ADR-0404. The named gaps file,
spec memo or `DECISIONS.md` must contain the point verbatim in the committed
tree. The flow requests the note from the implementer if missing and checks
for it before landing. A holds verdict goes to the implementer once as
a must-fix `Goal unmet:` finding. Another report of that point by the
implementer, or another holds verdict, ends the run stuck with the earlier
reason and the new report. A holds verdict can carry `repairable: true`: the
implementer can still reach the point in this run with the recordings, probes
and files it has. While the verdict says so and each repair changed the tree,
the point goes back to the implementer, for at most four repairs of one point,
and its reports in between end nothing. Later reviews receive the verdicts. They omit
a held point if repaired and give its current verdict if still outstanding.

Work and Review checkpoints with these points carry
`work_result: {"unmetReview": {...}}`, mapping each point's text to an empty
object while pending, or to its verdict fields without the number. All
landing checks still run. A landed result gives the planner
`forPlanner.openUnmet`, an array with the point text, verdict, reason and
file. The planner decides how to queue each point.

The optional `open` array records points of the goal that later phases
still have to make true or verify. The flow retains each point verbatim
with the role that reported it and gives the list to every later
implementer and reviewer. An open point by itself never stops the run.

The reviewer receives the backlog goal as printed by `tools/next-work`.
It checks each open point against the diff and any available judge results
and raises a goal finding for each concrete gap the evidence shows.
Points a later phase closed get no finding. When only verification by
the landing judges remains, the reviewer defers the point to landing.
The landing judges run after review.
A must-fix finding with `where` set to `other` and problem text starting
with `Goal unmet: ` goes to the implementer after the holdout-name check.
If a goal finding repeats the exact problem text of any goal finding
in the preceding review, the flow classes it (Findings that come back). Unless it lacks only a
recording, the run ends `stuck` with that problem text
as the reason and keeps the branch. The reviewer reuses the problem text
for a point that remains unmet. The unchanged-tree check also stops a
second must-fix review when the owners left the branch unchanged,
unless every one of its findings lacks only a recording.
With a changed branch, a new goal point returns to its owner within
the usual round limits. A review without a goal finding clears the streak.

## Recordings of a test app

A `fix` or `area` item can have the flow record a test app of its own at the
oracle; see [app recordings](app-recordings.md).

## Role handoffs (ADR-0153 and ADR-0154)

The run retains earlier handoffs for each role. The implementer gets the
review findings routed to it and the landing repair diagnostics. Each
probe finding it raised is numbered and paired with the probe author's
whole answer. The probe author gets the current findings and its earlier
numbered findings and answers. The reviewer starts a fresh session with
its earlier findings and the following implementer step's `summary` and
`probeFindings`, when there was such a step. Protected findings stay
with the roles allowed to see them. The flow stores an implementer's
finding or repeat reason that names a holdout probe, and a probe author's
answer that names a holdout probe in response to a holdout review finding,
as described in `harness/withheld-open-points.md`. Shared records use a
fixed sentence naming the affected areas.

An implementer that still disagrees with a probe answer raises it once
by number in `raisedAgain` and gives one sentence per number, in order,
in `raisedAgainReasons` explaining what the probe author's answer and
subsequent goldens leave unsettled. It leaves that finding out of
`probeFindings`. The probe author identifies a repeat by pairing each
earlier number in `alreadyAnswered` with its current finding number in
`alreadyAnsweredCurrent`, in the same order. The driver refuses answers
without the required explanation or match.

If either role identifies a repeat and the implementer received the
earlier answer before raising it, the flow checks whether a public golden
was committed on the branch after the answer in an area whose probes the
answer changed. If so, the first repeat goes back to the probe author
with the finding, the implementer's sentence when supplied, and the
earlier answer. The author can change or add a probe within the goal's
count and request its area, or explain why a probe cannot settle it or why
the count is used up. A refusal, a second repeat (including a numbered
rewording), or a repeat without a qualifying golden is a dispute. Each
entry starts with `answered probe finding raised again:` and gives the
current finding, the implementer's sentence if supplied, and the
earlier probe author's summary, in that order. The flow checks for
holdout names before recording each entry. A refused additional round
also includes that answer's summary. The same holdout rules apply to
the additional round and its saved exchanges.

`probe-recordings/<slug>.json` in the flow state directory holds the
public exchanges across runs of the kept branch with the same goal. Its
version 1 object has keys `version`, `item`, `goal`, and `exchanges`.
Each exchange has a positive `number`, its original finding's `root`
number, the answer's commit `tip`, the changed public probe `areas` it
requested, `finding`, `answer`, `summary`, and booleans `used` and
`recorded`. The latter remembers that a qualifying golden was committed
even if a later rebase changes its commit ID. For an interrupted
recording, the flow follows the item branch's Git reflog across completed
rebases. It checks commits after the answer on each side of a rebase,
excluding the replay itself and commits on main. The former remembers that
the flow handed back the finding's one additional round. A new branch
or successful landing clears the record. A different goal does not use
the record. An unreadable or invalid record stops the flow.

Disputed findings are withheld from further exchanges. The flow
continues with other findings, requested oracle runs, Work and Review.
While the item's probe set is open (PROMPT.md §7.6, "Bound of the
review"), a step that returns only disputes ends the run immediately;
in a closed set the run goes on. Committed work, new findings, requested
oracle areas and open goal points are processed when supplied alongside
a dispute. No run lands with a dispute open. The separate
three-in-a-row rule still applies.

Before entering Land with the set open, the flow ends `stuck` with all
recorded disputes in its reason. With the set closed, it asks the
reviewer once about the disputes it has not asked about, apart from the
review of the diff. The reviewer answers `disputes`, one entry per
classified dispute with its `number` and `class`: `probe-only` (it asks
only for a probe or a recording the closed set does not allow),
`violation` (of §2.3), `crash` (a crash or a hang), `lost-data` or
`wrong-result` (a wrong result in ordinary use). A `probe-only` entry
also has `gaps`, a `docs/known-gaps/<Module>/<Area>.md`, and `gap`, a
public statement of the behavior left open. An answer of another form,
or one that names a holdout probe, is invalid. A dispute of any other
class, or one left out, ends the run `stuck` with all recorded disputes.

Otherwise the implementer writes each dispute into its gaps file as
open, as the paragraph "When no rule explains the recordings" of
PROMPT.md §7.6 says, on a line that holds `Disputed probe finding
<digest>` (the digest of the dispute's text, as in
[review findings](review-findings.md)). The run goes on by its usual
steps. Before Land the flow looks for each such line in the committed
file (`git grep -F` at `HEAD`). A missing line ends the run `stuck` with
the disputes and the missing line in its reason; a search that fails also
ends the run. Disputes whose lines are there no longer end the run,
and their findings stay withheld from later exchanges.

In a closed set, a run that ends `waiting-for-oracle`, `blocked` or
`conflict-limit` keeps that status with disputes open. The flow keeps
them, version 1, in `disputes/<slug>.json` of the state directory:
`{"version":1,"item":<id>,"disputes":[[<number>,<text>,null or
[<gaps file>,<gap>]], ...]}`, written whenever they change. The next run
of the kept branch reads them, treats the set as closed, and settles
them before Land: it asks the reviewer about those without a
classification and the implementer to write any missing line. The record
is removed when the item lands, when a flow step ends the run `stuck`
with disputes in its reason, and when an item starts on a new branch. An unreadable or
inconsistent record is a harness defect.

Each task that accepts a repeat field lists the earlier numbers available
to that role, including on continuation, and asks for an empty array if
there are none. The probe author's task lists the assigned numbers of
the current findings separately. When the driver refuses finding numbers,
its run log and retry notice include the field, the submitted numbers
and the available numbers. Malformed text and containers in a number
field are reported by type to keep arbitrary worker text out of the log.

## Codex session checks (ADR-0151 and ADR-0154)

After every implementer step, the fix flow checks the committed branch diff
from the merge base with main. If it changes any path in `LONG_RUN_PATHS`
(`harness/long-run`, `harness/long_run_client.py`,
`harness/long_run_worker.py`, `harness/agent-run`, or `.claude/hooks/codex.py`),
the flow runs the item worktree's `harness/agent-run --check-long-run`
before review. With no changes in those paths, it starts no check session.
At the same points, the flow runs the worktree's
`harness/agent-run --check-resume` if the branch changes `harness/agent-run`
or `.claude/hooks/codex.py`. The commit sent to `harness/land` must have a
`works` result for every applicable check, including after a rebase by
pre-landing lints.

The long-run check starts one Codex implementer session in a scratch Git directory
under `.harness/`, using the checkout's hook, long-run scripts and broker,
the implementer's model and the active sandbox setting. The fixed task starts a
roughly twenty-second command that prints a token and exits 7, then waits in
later tool calls. The check uses direct shell tools so the judge can read each
command's event alongside the run files. While the implementer does not run
in Codex the check starts no session and prints `works` with that reason.

The resume check uses a scratch Git directory under `.harness/`, this
checkout's hook, the implementer's model and the active sandbox setting.
It gives the first step a random token that the judge keeps in memory.
After that process exits, it asks a second step to continue the recorded
session and return the token. A `works` verdict requires both
`session_mode: continued` and the token (`harness/agent-step.md`).

Each check prints one JSON line with string fields `status` and `reason`.

- `works` (exit 0) allows review and landing for the checked commit.
- `fails` (exit 1) returns the printed result to the implementer for repair.
  The same failure three times in a row ends the run `stuck`.
- `undetermined` (exit 75) means a usage limit, a stop signal, or another
  external cause prevented a verdict. The run ends `blocked`.

For each check, failed verdicts and dirty watched-path reports share a
limit of eight per item run. The eighth ends the run `stuck` with the latest diagnostic.

## Missing results across runs

A missing or mismatched result or an unknown status counts toward the
three-run limit. The dispatcher parks the branch and retries after the
retry hold (five minutes by default). The third such failure marks the
item stuck.

## Kept-branch phase records for resuming work, version 1

After Start rebases a kept branch, the flow may begin immediately after its
last completed phase. A readable, consistent completion record must exist.
The SHA-256 of the exact goal from `tools/next-work` and the branch patch-id
must match the record. The previous run must have recorded an outside cause.
The driver computes the patch-id by passing `git diff main...HEAD` to
`git patch-id --stable`. An empty diff has an empty patch-id. It also records a digest of the branch commits' author identities,
author times and messages to detect a new commit with the same overall diff.
A clean rebase can preserve this evidence. A repair during Start invalidates
the prior completion even when the patch-id is unchanged.

On any doubt the driver clears the completion and starts an area or baseline
at Spec and probes, or a fix, fuzz or app at Work. A skipped phase starts no
worker or oracle request. The log identifies the record and all four conditions
for each skip. The driver writes `start_phase` and `start_reason` to the run
metadata for `tools/dispatch status`. Resume never skips Land. Goals contain only
the item's requirements since any change to the goal restarts the phases.

The area flow records successful Spec and probes, Oracle, Work and Review
phases. The standalone fix flow records Work and Review. Probe and oracle
repairs in the fix flow belong to the surrounding Work and Review cycle.
The driver atomically replaces `harness/state/phases/<slug>.json` at run start,
at each successful phase boundary and at run end. The object has `version` (integer 1), `item`, `flow`
(`area` or `fix`), `pid` (the writer's process ID), `completed` and `end`.
A completion is null or an object with `phase`, `goal` (the SHA-256 hex
digest), `patch` (the patch-id), `commits` (the commit digest), `open`
(the accumulated open goal points) and `work_result` (null or the completed
fuzz or app command result for the planner). A repair that revisits a
completed phase or an earlier phase invalidates that completion. A parked or removed
worktree leaves this file in place.

The driver clears the previous end at the beginning of a run. A crash or
kill that leaves `end` null gives the run an unknown end. A recorded end is an
object with `kind` and `failure`, and for `item` also `given` where it is
known (see "Earlier verdicts" below). Its kind is one of the following.

- `landed` records the landed commit in `failure`.
- `outside` records the reason for a block, an unavailable oracle, a
  conflict limit, a dispatcher cancellation, a root checkout that stayed
  dirty for the hour a landing waits ([landing result](land-result.md#a-dirty-root)),
  or an explicitly identified harness defect such as an invalid tool result. A block can follow a check
  with only main or varying units. The dispatcher writes a cancellation end
  only for the matching stopped process with no recorded end.
- `item` records the item's own failure. This includes worker `unmet`, a
  terminal `Goal unmet` finding, and stops for repeated item failures. When a
  repair task describes the terminal failure, the driver saves its exact
  text. A terminal landing check replaces the original output path in that
  text with the durable `forPlanner.checkOutput` path. When the terminal
  text has no output path, the driver appends the saved path for context.
  The next run on the kept branch gives the saved text verbatim to its
  first ordinary implementer step. A rebase owner receives only the context
  for its assigned paths.

### Earlier verdicts

`given` is an object with `tip`, the item branch's commit, `main`, the merge
base of that commit and main, and `time`, in UTC as `YYYY-MM-DDTHH:MM:SSZ`.
It is taken when the run ends. When the saved text comes with a landing check
output, it is the one taken when that check failed.

Before the saved text the implementer reads that it is from an earlier run,
with the three values. The driver compares them with the current branch tip
and main, and compares the judging files between the two mains and between
the two tips: `Makefile`, `Package.swift`, `PROMPT.md`, everything below
`.claude`, `tools`, `harness` and `conformance/ProbeKit`,
`conformance/SMOKE.txt`, `conformance/TARGET_AREAS.txt`,
`conformance/VARYING.txt` and `conformance/quarantine.txt`. If any of the
branch, main or judging files has changed, or the files cannot be compared,
the text is called a hint to be checked and no open finding. A record without
`given` is such a hint too. Output of the running run is handed over without
these words. Every implementer task says that what the implementer cannot
check himself, such as the pass rates of an area, is judged by the landing
and does not belong in `unmet`.

For a kept branch with no phase record on its first start, the driver can
recover a completion from the newest matching archived run in
`harness/state/history/`. The log must prove a successful phase and a
classified outside end. In old logs an accepted reviewer answer followed
directly by Land proves Review. The log must have the same goal, and every
commit must have author and committer timestamps strictly before the recorded
phase end. Incomplete, ambiguous or later evidence starts at the first phase.

After an item-owned landing check failure, the fix flow remembers the patch-id
and its saved judge output for the run. If that patch-id returns,
the flow sends the saved output back for repair before another landing,
unless main has [listed](failure-origin.md#listed-units) every unit that was
the item's.
Failure-unit lists of more than 4,096 UTF-8 bytes are passed by path to
read-only JSON files in `harness/state/task-inputs/`. Smaller lists are
included directly in the task. The files stay available when a run is
archived and its terminal failure text is reused by a later run.
Before entering Land again, it judges the public probes supplied for holdout
repairs using the [filtered public JSON verdict](../tools/comparator/README.md).
A failing verdict returns to Work with the output.

The driver's log records `completed phase Review goal <digest> patch-id <patch>`,
`phase Land`, and `shell end <seconds>s exit <status> [.] harness/land <item>`.
The dispatcher watch uses these records to detect a Land entered with a
reviewed patch-id from a Land whose command exited 1 in the same run.

For review repairs, the area and fix flows retain the previous review's patch-id,
tree, and owner answers in the run. A review with must-fix findings on the same
patch-id and unchanged tree stops with the new findings and the previous
exchange (ADR-0230). The tree comparison includes probes and goldens. The
reason identifies sealed findings by their position in the review. The probe
author receives them and the flow records them as unanswered when the author's
step leaves the tree unchanged.

The driver records `entered phase <phase> patch-id <patch> tip <commit>`
immediately before the corresponding `phase <phase>` line for item phases
after Start. The tip is read from the item branch ref. The watcher tracks
branch changes using that tip. For older records without tips, it uses
patch-ids from phase entries and completions.

The live-run activity watch uses the patch-id in every phase entry and
completion. It records the time of the first patch-id and of each change.
Distinct successive `phase <phase>` lines count as phase changes. Each
`agent <role> start` line counts as an agent start. The `run <flow> <args>`
record supplies the backlog kind from the JSON arguments, falling back
to the flow for older logs. The watcher also uses the shell start and end
records for `harness/oracle-request` to recognize waits outside Oracle.
The dispatcher uses these records for
[status and live-run alarms](dispatch-status.md).
