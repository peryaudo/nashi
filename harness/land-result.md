<!-- SPDX-License-Identifier: Apache-2.0 -->
# Landing result, version 1

`harness/land <id>` writes one JSON object on one line. It contains the
`item` ID, `status`, `commit` (short hash on success, otherwise null) and
`phases` (timings when available, including `app-scenario_s` when the live scenario runs). Only `merged` exits 0. A reported
failure exits 1. A command failure without a result stops the flow. The optional
`landing_row` identifies the call in [landing rows](landing-rows.md), where
the flow attaches any subsequent failure-origin verdict.

For app and fuzz items the flow supplies `--command <shell-command>`.
After the ordinary check passes, landing runs that command in the item
worktree, outside the main lock. If the final rebase changes HEAD, the
command runs again on the new commit before merging. A merged report
includes `command: {exit, result}`, with the command's integer exit status
and the bounded tail of its combined output. The merge and the exit
status of `harness/land` still describe the ordinary landing. A nonzero
item command does not prevent the merge. The flow ends that item stuck
with the merged commit and command diagnostic instead of closing its
backlog line.

## Admission to the landing check

On full processors, landing admits at most one fifth of the available
hardware threads, rounded up with a minimum of two (seven on 32).
`NASHI_FULL_CPU_CHECKS` overrides the number. Admission can go above the
limit when the five-minute average of whole-machine CPU utilization is
below 90%, using the same profiler samples and threshold as `tools/load`.
Missing coverage cannot establish that the processors are free.

The check line uses the ticket format below. The admission lock serializes
decisions on the tickets in `.git/nashi-check-line/`. The first rank of
main's backlog precedes the others, with arrival order within each rank.
An admitted ticket moves to `.git/nashi-check-active/` and keeps its
exclusive lock through preparation and the check. A stopped or ended
landing is passed over. A check releases its place as soon as it ends.
Nightly, confirmations, independent checks, failure-origin replays and
the subsequent landing build use no check place.

After admission, landing rebases onto current main and tries clashes
before it starts the check. A rebase conflict is reported immediately.
If landing must wait for another item, it yields its place and keeps the
same clash record locked. After that wait it seeks admission again before
refreshing the rebase and comparisons. If a trial ends a running check
early, landing reports any rebase stop before seeking admission again.
Keeping a passed check, the later build line and the wait for a clean
root take no check place.

`check_wait_s` is the sum of the waits for check admission in the attempt.
The run log records `waiting for a place to check (<number> ahead)` on
entering a wait and `wait for a place to check ended after <seconds>s`
on admission. Dispatch status shows the live wait, and dispatch watch
excludes it from Land timing and suspends the Land hang alarm during it.

The throughput recount used the retained run and history logs through
December 27, 2026. It took 48 landing commands of at least 35 minutes
with a recorded check total, treated the shell start as the estimated check
start, and distributed each completion in proportion to the part of its
check spent at each concurrency. The rates were 3.44 checks/hour with
four or five concurrent checks (4.65 hours), 4.88 with six or seven
(2.98 hours) and 5.00 with eight or nine (0.91 hours). The short higher
band and the difference of 0.12 checks/hour leave the ADR-0382 default
in place. The estimate includes any preparation in the shell start
timestamp and does not isolate processor contention from other changes.

## Build before the fast-forward

When main has gained commits since the tip that passed `make check`, and
both these commits and the item change a file the build reads (the list is
`BUILD_READS` in `harness/built_main.py`), the landing stands in line behind the
lock `.git/nashi-land.lock`, rebases, and builds the new tip in the item
worktree with `tools/build --build-tests` before the fast-forward (ADR-0340).
The line lock is held from that rebase to the end of the command, the item
command included; the lock of `harness/commit-main` is held only for the
last rebase and the fast-forward. If that rebase brings another such file,
the landing releases the main lock and builds again, still in line. The
kernel frees the line lock of a killed landing. A landing that stood in
line reports `waited_s`, the seconds it waited for the line,
`others_waiting`, how many other landings waited in it when this one got it,
and `built_s`, the seconds of all its builds; other landings have none of
these fields. A failed
build is `check-failed`, with an `output` file of the form of `make check`
for the one command `tools/build --build-tests`. An exit status of the
build other than 0 and 3 is `error`. The build runs at normal priority also
in a run of lower priority ([run-priority.md](run-priority.md),
"The build of a landing in line").

## The line

When the line gets free, its next holder is a waiting landing whose item is
of the first rank ([run-priority.md](run-priority.md), "The first rank"), and
within a rank the one that has waited longest. The rank is the `first_rank` of
`tools/next-work --stdin` for main's `BACKLOG.md` at that moment. A rank that
cannot be read counts as not the first, and `rank_unread` says why. The holder
is never interrupted.

`.git/nashi-land.lock` alone makes the holder, so no two landings hold the
line. Each waiting landing also keeps a ticket, `.git/nashi-line/<20 digits of
CLOCK_MONOTONIC in nanoseconds>-<pid>`, which holds its item ID and on which it
keeps an exclusive `flock`. Whoever gets the lock reads the tickets and lets
it go again unless its own is first. A ticket without its lock is that of an
ended landing and is removed; the ticket of a stopped process is passed over.
An entry that is no such file is `error`. A landing of the version before has
no ticket and waits at the lock alone: the lock keeps it and the others apart,
but it has no place in the order and `others_waiting` does not count it.
`harness/landing_line.py` is the one implementation.

`interface_differences` is there, whatever the status, when a build of the
landing (`make check` or the build of the tip) named a unit of the Nashi target
whose interface differs from its record ([target-reuse.md](target-reuse.md)):
a sorted array of the unit names. The flow hands it to the planner as
`forPlanner.interfaceDifferences`. It changes no status.

A merged landing records main's new commit among the
[built commits of main](failure-origin.md#built-commits-of-main) when its
build is the one the landing saw succeed. `built_record` is a diagnostic
about that record; it does not change the status.

After it records that commit, the landing keeps its build for the first build of
new worktrees ([first-build.md](first-build.md)). `first_build` is the last line
of that step: `tools/build: kept`, or why nothing is kept. It does not change the
status.

`kept_build` is the commit of main whose kept build the landing's check, or its later build of a
rebased tip, took in place of making every unit of the Nashi target
([first-build.md](first-build.md), "A check that takes the kept build"). It is absent where every
unit was made. A target that was taken is not kept, which `first_build` then says.

Before `make check`, a landing waits for an earlier live landing that brings a
public declaration it brings too, or with whose tip on main its own would not
replay, and rebases again, as [landing-clashes.md](landing-clashes.md)
states. Its report has `clash_wait_s` and `clashes`. `clash_unread` says that
the declaration comparison was omitted after a second timeout or because a
source file or an `api-docs` document did not parse. `clash_trial_failed` says
why two trials onto an earlier landing yielded no answer. Other errors in the
comparison still end the landing.

## Groups

Landings that wait in line are built once and land together (ADR-0373).
`harness/landing_group.py` keeps what they tell each other, `harness/land`
does the rest.

A landing that enters the line offers the tip it passed
(`.git/nashi-group/offer-<ticket>.json`, `{"item","tip"}`), unless it has an
item command, a flaky repair record or a probe repair record of its own: such
a landing is neither taken along nor takes others. The holder of the line that
has an offer rebases itself as before and then goes through the waiting
landings in the order of the line until it has at most three members. A member
is taken when its branch and clean worktree still hold the offered tip and
that tip rebases onto the one before it, with the rules of the landing's own
rebase. A landing whose rebase meets a conflict stays where it is in line and
lands behind the group alone, with the rules for a conflict. The rebases are
made in the worktree `.worktrees/_land-group`; the members' branches and
worktrees are not touched. The holder builds the top there with
`tools/build --build-tests`, every unit of the target from nothing, once. A
build of a killed holder that still runs there keeps the next holder from
grouping.

When main moved on by changes the build does not read, the chain is rebased
again and the build stands. Otherwise, and when a member has ended, was
stopped or changed, the group is dropped and formed anew from those that wait,
with a new build. Main is fast-forwarded once, to the top, so it holds the
whole group or nothing of it. A killed holder leaves the line to the others,
which go on as landings that wait. A dirty root ends the holder as
[A dirty root](#a-dirty-root) says, and the members go on.

When the build of the group fails, nothing of it reaches main and no item is
blamed: the offers are withdrawn, and the holder and then each member in the
order of the line builds its own tip, as a landing alone does.

Before the fast-forward the holder writes for each item
`.git/nashi-group/merged-<slug>.json`:
`{"item","tip","commit","top","built","items","since","built_s"}`, the item's
tip and the commit that stands for it, the top, the top that was built, the
items and the holder's start and build seconds. The record counts only while
main holds `commit`. A waiting landing with such a record goes first in the
line, answers and ends; so does a later landing of the item whose HEAD is
`tip`, without a check. Each then removes its own worktree and record and
pushes. The holder records the built top and keeps its build; a member does it
where a killed holder left it undone. Only the top is a
[built commit of main](failure-origin.md#built-commits-of-main).

The answer of each item of a group has its own `commit` and `group`, the item
IDs in their order, the holder first. `built_s` of a member is the holder's.
`group_failed` says why no group could be made; the landing then goes on
alone.

## A conflict found while the check runs

While `make check` runs, the landing reads main's tip every 20 seconds.
When it has changed, a trial (`harness/land_trial.py`, a process of its
own) replays the commits of the tip under check onto the new main, one
after another as `git rebase --merge` does, with `git merge-tree`, the
configured merge drivers and the attributes of the tree each commit is
replayed on. The drivers find there the state of a rebase they read,
`rebase-merge/orig-head` (the tip under check) and `rebase-merge/onto`
(the new main). It works in a bare repository that borrows the objects of
the item's, in a directory `nashi-trial-*` of the worktree's git
directory: it writes no ref, no worktree and no object of the repository.
It takes neither a build slot nor the lock of main. A trial budgets 30
seconds of processor time across the trial, Git and Git's children. It has
595 seconds of elapsed time plus time to terminate and reap processes,
bounded to ten minutes in total. It removes its directory and ends when
the landing does. The next trial removes what a killed one left. A merge
driver must be named by a path that does not depend on the directory it
runs in, as `tools/setup` registers Nashi's.

The trial replays past a stop when each conflicted path is `BACKLOG.md`, a
[record, test or gaps file](#a-passed-check-kept-through-a-conflict-in-record-files),
or a judged file for which the flow takes main's (goldens, `PASSING.txt`,
`VARYING.txt`, `STATUS.json`). A test or gaps conflict can still require a
worker to resolve it after the check. Any
other stop ends the check: the processes the landing started get SIGTERM
and, 2 seconds later, SIGKILL, the shared oracle daemon excepted. Then the
landing rebases the worktree and reports the stop of that rebase as it
reports one after the check: `status: conflict` with `pending` or with
`paths` and `protected`, and `diagnostics`. It adds
`early: {main, paths}`, the revision the rebase was onto and the paths of
its stop, redacted as `paths` of a dirty report are. The report has no
`phases`, and the output of the ended check is removed, so no signature
or replay is made of it. If that rebase does not stop after all, the
check starts again on the new tip.

When a trial gives no answer, the check runs on and `trial_failed` gives the
most recent trial diagnostic. The landing tries the same main again after one
minute, doubling the delay after each unanswered attempt up to ten minutes.
A new main replaces the pending retry and starts with the one-minute delay.
At most one trial runs at a time. `make check-records` is not watched.

The report's `trials` object counts `made`, `repeated` and `given_up`
across the pre-check and in-check trials. Repeats count toward `made`.
`given_up` counts comparisons abandoned after the pre-check retry or
abandoned during the check because main moved or the check ended.

## A passed check kept through a conflict in record files

The record files are `DECISIONS.md`, `THIRD_PARTY_NOTICES.md`, `NOTICE` and
`docs/` without `docs/known-gaps/` and `docs/known-gaps.md`
(`harness/record_files.py`, the one list of them; ADR-0340). `api-docs/` is
not one. `harness/record_files.py --check`, a lint of every `make check`,
fails when something a build, unit test, probe or `tools/conform` reads
names one of them outside a comment. Its exceptions are listed in the file
with their reasons. A file that has such a reader leaves the list.

For this rule, test paths are under `Tests/`, `harness/tests/` and any
`Tests/` directory below `Sources/`, regardless of depth. Gap paths are
`docs/known-gaps.md` and paths below `docs/known-gaps/`. A product build,
probe or judge that reads one of these paths makes the conflict ineligible.
The reader check in
`harness/record_files.py` looks for references and symbolic links in those
inputs. It allows the test wiring, the gaps readers rerun here, and references
that print a name without reading the file.

When `make check` passes, the landing records the tip and the main under it
in `nashi-passed.json` of the worktree's git directory. The current format is
`PASSED_FIELDS` in `harness/land`. Rebases by `harness/land` and
`harness/preland-lints` track the tip and the paths of every conflict since
the pass. The next landing computes the same rebase of the checked tip onto
the main under HEAD in Git's object database, taking what Git leaves at each
conflict. It compares the trees by path, content and mode outside the
conflicted paths. `BACKLOG.md` must equal main's copy.

For record conflicts alone, the landing runs `make check-records`. It runs
the lints, the self-tests that read record files where the full check selects
them, and the API usage check where the full check selects it.
For a test or gaps conflict, it runs `make check-resolved`. The inputs to
`tools/check --resolved` are `NASHI_RESOLVED_PATHS`, a JSON array of distinct
worktree-relative conflict paths, and `NASHI_RESOLVED_ITEM`, the item id.
It runs every lint and builds the target and all unit-test programs. It runs
the entire Python test file or harness self-test when one conflicted, and the
whole XCTest suites declared or extended in a conflicted Swift test file.
`tools/build --suites-in <file.swift>...` is the discovery command. Its
version 1 response is a JSON array of distinct XCTest suite names on
standard output with exit 0. An empty array asks for all unit tests.
A nonzero status gives a diagnostic and rejects the reduced check. A helper,
fixture, removed test or file without identifiable XCTest suites calls for
all unit tests. This fallback also runs the harness self-tests, which can read fixtures in
any of the test directories. The live judge scripts and their shared test
helpers require the full check.
A gaps conflict reruns the sealed overfit rule on the resolved full build for
the item's area and areas named by its changed probes, goldens, spec memos
and gaps files. The rule publishes only area verdicts.

A conflict outside these files, a reader that disqualifies a resolved path,
a change beside the resolution, a failed follow-up check, or the absence of
a full pass requires `make check`. The build of the tip being landed still
applies as above.

## A failed check that is continued

A case that main lists after the check read the list, but before the run is
over, costs no second check. Where `make check` of a landing fails, the check
[recorded its run as whole](check-signature.md#check-run-record-version-1), and
HEAD is the checked tip in a clean worktree, `harness/land` keeps the check in
`nashi-listed.json` of the worktree's git directory: the tip, the main under it,
the failed commands and the SHA-256 of `.build/check.out`. The report then has
`continuable: true`. `listed_record` says why a check that should have been kept
was not.

The flow asks [failure origin](failure-origin.md#listed-units) as after any
failed landing. Where every unit of a `continuable` landing is `listed`, it
calls `harness/land <id> --listed` (with `--command` where the item has one),
without pre-landing lints, whose rebase would leave the checked tip. `--listed`
goes on with the kept check only if all of these hold:

- HEAD is the checked tip, and the worktree is clean (else `dirty`, as ever);
- `.build/check.out` is byte for byte the report of that check, ends with its
  `make check: FAILED: ` line and is not cut;
- each command the check failed exited 1 and, by the entries of main's list but
  those the item itself repairs, all the cases it names are
  [listed](check-signature.md#flaky-test-list).

Then the check counts as passed: `judged` is `kept`, and the landing goes on as
after its own check, with the rebase, the build of a new tip, the item command
and the fast-forward. The record of the passed check says `listed: true`, and it
stands only for this landing and its [wait for a clean root](#a-dirty-root): a
landing of it that ends with any status but `root-dirty` removes it, so the next
one runs `make check`. Otherwise the status is `anew` (exit 1) with a `reason`,
and nothing was rebased, judged or merged; the flow lands anew as it does for
any listed failure. The kept check serves one attempt. A landing without
`--listed` removes it.

## The root's index lock

A git command outside the lock of `harness/commit-main` may hold the index of
the root checkout for a moment. The fast-forward, like the writes of the index
in `harness/commit-main` and `tools/next-work`, then waits for up to 60 seconds
(`harness/root_index.py`) and fails as before after that, naming the lock, its
age and the processes seen. No program removes the lock.

## A dirty root

The fast-forward needs a root checkout without uncommitted changes and the
lock of `harness/commit-main`. A landing that finds them otherwise tries
again every second for five minutes, releasing the lock between attempts, so
that the commit it waits for can be made. From the first dirty root on, the
record of the passed check has `waiting: true`. A later landing whose HEAD is
the tip that record stands for (the checked one, or what the clean rebases of
`harness/land` and `harness/preland-lints` made of it), with no stop since,
does not run `make check` or `make check-records`. It goes on where a landing
goes on after its check: the rebase onto the main of then, and the build of the
new tip where both sides changed what the build reads. A rebase that stops is
a `conflict` as ever, and after it the rules for record files apply. A HEAD
that differs, or a record that is missing or malformed, is checked whole.

When the root is dirty still after five minutes, the report is `root-dirty`
with `paths`, the paths that were dirty during the wait, redacted as `paths`
of a dirty report are, and `root_wait_s`, the seconds from the first dirty
root to the report. A landing with another status that waited has
`root_wait_s` too. `harness/flows/fix.py` keeps the worktree and asks for the
landing again until the `root_wait_s` of these reports add up to an hour.
Then the run ends `stuck` with a reason starting `root-dirty`, which gives the
seconds waited and the paths, as an end from outside the item (the
[kept phase record](item-result.md)), so that the next run starts at Land.

While a landing waits, it keeps the root wait record, version 1, in
`harness/state/root-wait/<slug>.json` (under `NASHI_STATE_DIR` when set):
`{"version": 1, "item": <id>, "since": <Unix time of the first dirty root>,
"paths": [...]}`. A landing that ends otherwise than `root-dirty` removes it,
and the flow removes it before its first landing and when it gives up.
`tools/dispatch status` shows it ([dispatcher status](dispatch-status.md)).
`root_wait_record` in a report says that the record could not be read,
written or removed.

A report of a landing that came to this choice has `judged: {way, why}`.
`way` is `kept` or `checked`; `why` is one sentence: what stood for the
passed check, or why the whole check ran. When a passed-check record names
conflicts, `conflict_check: {target, paths}` names the check attempted for
those paths. `judged.way` records whether it sufficed. The target is
`check` when the landing went directly to the full check. A failed follow-up
check also reports its `exit` status.

For `dirty`, `paths` is a nonempty array of distinct worktree-relative
paths. It includes staged and unstaged changes, both sides of moves and
individual untracked files that Git does not ignore. The boolean
`protected` is true if any path is off limits to the implementer, including
`api-docs/` and paths restricted by the root hook for that item. Holdout
paths stop at the area directory and queue paths at the queue directory.

`harness/flows/fix.py` compares the set of paths across editable dirty
reports from both landing and pre-landing lints (ADR-0122). A new set
goes to the implementer, then back to review. The second consecutive
report of the same set goes to the implementer with a warning that
the previous repair changed nothing. The third stops the run with the
paths in the reason. Protected changes and dirty baseline items stop
immediately with the paths. Invalid reports stop without a retry.
`harness/tests/test_dispatch.py` exercises both sides for area and fix items.

With `NASHI_REBASE_OWNERS=1`, `conflict` carries `pending: true` and
leaves the rebase paused. For a driver refusal, the optional `diagnostics`
object maps each unmerged path to `driver` (the executable basename),
`kind` (`conflict` or `malformed`), and `messages` (all diagnostic lines for
that path). The effective Git merge attribute identifies the driver. The
flow reads the index and resolves the stop through the
[shared owner rules](item-result.md#resolve-rebase-conflicts-by-path-and-owner).
During a flow-owned rebase the Nashi drivers report a malformed side as a
conflict. The flow validates the completed file using the driver command
`--validate <file> <path>`. Exit 0 means the driver reader accepted it,
exit 2 gives a document diagnostic on standard error, and any other
failure is a harness error.
This covers both the initial rebase and the rebase under the main lock.
The command releases the lock before the flow calls any owner. After the rebase completes,
the flow runs the applicable Codex session checks and Review before
retrying the landing checks. Standalone calls
abort the rebase and report `paths` and `protected` with the same redaction
as a dirty report.

If a rebase fails without unmerged paths, `error` carries a `reason`.
The command aborts a rebase it started and reports any failure to inspect
or abort it. If a held branch ref leaves HEAD detached after a successful
abort, the command reattaches HEAD once it verifies the original tip.
The reason includes the exit status and the last 16 lines
and at most 2,048 characters of each output stream. Holdout paths stop
at the area and queue paths at the queue directory, with the rest of
that diagnostic line removed. A rebase found in progress before the
command attempts one is left in place.

The optional `cause` is one of the following. The flow uses it to end
the run `blocked` and sends the reason to the planner.

- `git-lock` for Git reporting a held lock or a ref changed by another writer.
- `rebase-in-progress` for a rebase already under way.
- `merge-driver` for Git reporting an internal merge failure with a
  custom merge driver exit above 128 recorded in its Trace2 events.

Other errors end the run `stuck` with the reason, including failures to
inspect unmerged paths, abort the rebase or restore HEAD. These rules also apply to
[pre-landing lints](preland-lints.md) (ADR-0159).

`judge-changed` gives the affected `paths`. `check-failed` gives the
`output` file. `root-dirty` refers to the root checkout and follows
[A dirty root](#a-dirty-root) and the retry rule in `harness/item-result.md`. A successful merge may
include a cleanup `warning` or a failed `push` diagnostic.

After the item id and optional `--listed`, the flow can pass
`--unmet-notes <json>` (ADR-0404). The JSON object maps each open point's
verbatim text to its gaps file, spec memo or `DECISIONS.md`. Such a landing
goes alone. Under the main lock after the final rebase, the committed
regular text files must still contain those points. If any is missing,
`unmet-note-missing` exits 1 before the fast-forward, and the flow asks
for a note repair. The ordinary checks and their continuation rules apply.

`waiting-for-oracle` gives the `output` file and `phases.oracle_waiting: true` when the live app-tree
judge returns status 6 and all other checks pass. The check writes this flag into
`.build/check-phases.json` because `make` translates a nonzero command exit status. The flow parks
the item as `waiting-for-oracle`, with no landing failure units or implementer repair. If another check
fails, only that ordinary failure contributes a failure unit and the live oracle check is retried on
the next landing attempt.

`judge-unable` gives the `output` file and a nonempty string
`phases.judge_unable` when a `tools/conform` command exits 3. The check
records each such command, status and its redacted diagnostic in
`.build/check-phases.json` before `make` translates the exit status.
The string retains the diagnostic even when the normal failed-output
report truncates it. The flow retries the landing once without calling
workers or checking failure origin. If another landing check is also
failing, the entire check is retried. A second unavailable judge ends
`blocked` with the latest command and diagnostic, so the dispatcher parks
and retries the item later. The flow also accepts `check-failed` with this
field from an older landing command.

For `check-failed`, the flow reads [failure units](check-signature.md)
from `output` and checks their [origin](failure-origin.md). Only `item`
units go to workers. A landing without any follows the retry and
`blocked` rules in [item results](item-result.md). If a unit returns
after its owner answered it in this run, the run ends `stuck` even when
other units changed. Conflicts preserve the answered units.
`judge-changed` stops immediately.

The flow routes failures by check using `CHECK_OWNERS` in `harness/flow_common.py`.
The spec author gets memo and API documentation checks, including incomplete transcription and type index entries. The probe
author gets missing compile probes, probe lint failures and holdout ratchet failures with a
[sealed report](check-signature.md#sealed-landing-reports-for-probe-authors). The
implementer gets build, unit test, source lint and behavior failures,
and any check missing from the table. Each owner sees the original
check name and its assigned diagnostics. The fix flow delegates the
spec repair to its implementer.

The flow restarts at the earliest required phase. It passes the spec
repair summary to the probe author, requests and commits goldens in
Oracle, and gives Work the preceding repair summaries. The probe
author returns every area needing a request. An area spec repair also
refreshes the item's area. Review runs again before the next landing.
A worker's `unmet` answer stops the run.

For a holdout ratchet failure assigned to the item, the probe
author reads the sealed report and commits public probes that exercise
the same member and kind of input, using original source. The answer
reports only public coverage and areas. The flow stops if the author
reports existing coverage or if a previously answered holdout failure
returns, even when the second report has a different path. Otherwise the
flow requests and commits goldens for the affected areas, hands the new
public probes to the implementer and runs Review before landing again.

An overfit failure of the item, a unit whose area the probe run's block
names on an `OVERFIT` line, goes to the probe author in Spec and probes and
never to the implementer, in every flow. The probe author compares the
area's two sets with its memo and adds public probes with inputs of their
own for what the public set leaves out, at most fifteen over one run of an
item, also where the probe set is closed. The flow passes on nothing of that
answer. It reads the commits instead: they may only add public probes of the
failed areas and change what is not a probe or golden, and neither their
messages nor their added lines may say a word of the holdout. Otherwise, or
when more probes were added than are left of the fifteen, the run ends
stuck. It also ends stuck, for the planner, when no public probe was added
or the fifteen are used up. The new probes then go to the oracle, Work gets
the new goldens, and Review and Land follow. Other owners' failures of the
same landing keep their routes. A holdout ratchet failure of the same area
is repaired as above after the overfit probes have their goldens, so the
probe author may name one of them as covering it.

For an area or baseline item, a `harness/holdout-names-check` diagnostic
naming a holdout area goes to the probe author in a sealed step
when the printed path belongs to its memo, public probe or golden tree,
module API listing or module sources. The step receives the lint's
sealed change report and the assigned diagnostics. Other owners receive
only their assigned diagnostics through the usual routing. The probe
author promotes the colliding probes and adds holdout replacements.
The flow requests and commits goldens for every named holdout area,
including other areas, and goes back to Land when no other repair is needed.

## Checks ended for an item fault

A flow gives each run a private version 1 landing check record
`{"version":1,"ends":N,"units":[[command,unit], ...]}`. A command-wide unit
has only the command field. The state begins empty. Failure-origin records
the units it assigned to the item at the most recent failed landing.
A retry tries individually selectable Python and XCTest cases first in their
phase. A selector that no longer resolves gives no verdict. The full commands
then run concurrently as usual.

On the first two early ends in a run, a check command can report a
fault in a changed Python test file, a case in a changed XCTest suite, a tree
rule diagnostic naming a changed path, or a unit failure-origin assigned at the
preceding failed landing. The check consults the flaky list in the worktree and
main's latest additions before it ends on any case. After two early ends the
check completes and reports every failure. Standalone checks have no run record.

Standalone Python tests report failures from the outer unittest result as
they arrive. When a file runs via `in_parts`, each part reports through
the same case channel. The build reports XCTest case endings from the runner's output
and the Python build test runner reports its own named failures. Python
records include the failure kind and traceback. The runners escape NUL bytes.
Standalone Python records omit diagnostic lines as needed to fit the 8192-byte
record limit. Build Python records carry the marked runner failure block
under the case limits in check-signature.md and a 1 MiB record limit.
Swift diagnostics start with the last assertion line for suite attribution
(empty when there is no assertion), followed by the marked assertion messages,
including continuation lines, under the case limits in check-signature.md
and a 1 MiB record limit.
The runners append
version 1 JSON lines with `kind`, `case`, and `diagnostic` strings to a
private channel scoped to the check command. The check can decide on those
cases before the command returns. It lists a command interrupted this way
among the commands with no complete answer. For conform and fuzz discovery, the check attributes failed cases from the
completed command report when a module resolves to one test file in the
command's discovery roots. The ordinary command transcript and exit status
still decide the verdict when the check runs to completion.

The check sends a version 1 private handoff containing the decisive command,
its redacted failure output, the reason and failure unit, and the commands
that have yet to give a result. The landing watcher terminates and reaps the
check's processes with the same shared-oracle exception as a rebase stop.
The output has `make check: ended early for an item fault` and
`make check: no answer` lines, followed by the ordinary failed command record.
The result is `check-failed`, with `phases.ended_early_s` measuring the check
through cleanup. The companion [pre-landing lint report](preland-lints.md#extra-tests-from-the-item-and-its-last-failed-landing)
names deferred tests. The landing result includes those tests' processor
seconds as `phases.preland_extra_cpu_s` when the pre-landing worker ran.
The flow routes the check report through failure-origin. It assigns
a command's reported cases directly to the item when they all come from its
changed Python or Swift test files. An early-ended check is never kept. Only a full
passing check can authorize landing.
