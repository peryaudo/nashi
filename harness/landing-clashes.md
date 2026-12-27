<!-- SPDX-License-Identifier: Apache-2.0 -->
# Landings that wait for each other, version 2

`harness/landing_clashes.py` keeps two item branches from each spending a
test hour on a declaration both bring, or on changes that conflict
(ADR-0343, ADR-0393). For declarations it reads Swift files under
`Sources/` and `api-docs/*.json`, both by `git show`, and never a probe, a
golden or the holdout.

## What a branch brings

The files compared are the `.swift` files under `Sources/` that differ
between the merge base with `main` and the tip, read on both sides with
`tools/swift-decls` (format 5 or later of its README). A declaration is
keyed by name and kind, as `api-docs` names it; a conformance written after
a colon is the symbol `<type>:<protocol>`. The kinds `method`, `function`
and `operator` are `func`; `property` is `var`; `struct`, `class`, `enum`
and `protocol` are `type`; `initializer` is `init`. A branch brings a key
when its tip declares it more often than the base with a body that traps,
or more often with one that does not: a new declaration, a further
overload, or a trap replaced or added. A move between files, a use and a
changed body bring nothing. Only names that `api-docs` of `main` or of the
branch holds count. Names that are not public, as of the storage of a type,
are not found; the build of `harness/land-builds` finds those.

## Records

After its first rebase and before `make check`, `harness/land` computes
what its branch brings and writes `.git/nashi-landing/<slug>.json` in the
root repository, also when it brings nothing:
`{"version":1,"item":<id>,"tip":<commit>,"declarations":[<declaration>]}`,
with the tip that the rebase gave. It holds an exclusive `flock` on the file
until it fast-forwards main or ends. It refreshes the same record after
rebasing and still compares only with landings that registered earlier.
A `<declaration>` is
`{"name","kind","modules","areas","files"}`. The record's `version` stays 1:
it only gained `tip`, which a landing of the version before ignores, and a
record without it is of such a landing and is not tried. Records are written
and read under `.git/nashi-landing.lock`, so of two landings only the later
one sees the other, and no two wait for each other. An unlocked record is
left by a dead landing and is removed.

## The trial

For each earlier live record with a `tip`, the landing tries by
`harness/land_trial.py` whether its own tip still replays once the earlier
one is on main: the earlier tip is replayed onto the main under the landing's
own tip, then the landing's tip onto the result, both as
[land-result.md](land-result.md), "A conflict found while the check runs",
states, within the same processor and elapsed-time budgets. The pre-check
trial counts stops in test and gaps files as conflicts, since they can
require a worker and another judge run. The trial during a running check
lets that check finish through such stops. A stop in record files or judged
files alone is none. If a trial gives no answer, the landing tries it once
more. With no answer after both attempts, the trial supplies no reason to
wait and the report gives its diagnostic in `clash_trial_failed`. A shared
public declaration still makes the landing wait.

## The wait

A landing waits for an earlier live record that shares a key with it or with
whose tip its own conflicts. A landing of an item of the first rank
([run-priority.md](run-priority.md), "The first rank", read from main's
`BACKLOG.md` at that moment) waits for no item outside it, for either reason;
a rank that cannot be read counts as not the first, and `rank_unread` says
why. The landing waits until that record's lock is free, at most 7200 seconds
for all of them together (`NASHI_LANDING_CLASH_WAIT_S`, 1 to 7200, shortens
it). Before waiting it keeps its own clash record locked and gives up its
[place to check](land-result.md#admission-to-the-landing-check).
Then it seeks admission again, rebases, and compares against earlier
landings whose tips it has not already waited for. A conflict of that
rebase is reported before the check. It runs no build and no test while
it waits. It writes what it waits for to the run's `log` and to
standard error. Git gets 30 seconds of processor time per command and
`tools/swift-decls` gets 60. Both count their descendants and have a
595-second elapsed-time backstop. A timeout retries the declaration comparison
once from the start. The landing omits the comparison after a second timeout
and reports why in `clash_unread`. A source file or an `api-docs` document
that does not parse also omits the comparison, since `make check` judges
the tip. A malformed landing record, missing reader or other command failure
ends the landing with `error`.

The reader is `.build/debug/swift-decls` of the item's worktree, else of the
root checkout. It is needed only where a Swift file under `Sources/`
changed.

## What the workers are told

The landing result of a landing that waited has `clash_wait_s` and
`clashes`, a list of
`{"item","ended":<boolean>,"declarations":[<declaration>]}`; `ended` is
false when the wait ran out. `declarations` are the shared ones as the
other item brings them, and may be empty. Where the changes conflict, the
entry also has `files`, the paths of the first stop of the trial, redacted
as those of a `dirty` report are. The flow keeps the notice in
`harness/state/clashes/<slug>.txt` until the item's implementer has answered
a task that holds it, or the item lands.

The first Work task of a run lists what every other item branch checked out
under `.worktrees/` brings, as information. A branch whose declarations
cannot be read is named with the reason. A list above 4096 bytes is a file
in `harness/state/task-inputs/`.

## Load measurements

Each condition had three samples. The tables give the smallest elapsed and CPU
times in seconds, measured separately. Unconfined runs used all 32 available
processors with no added loops. Confined runs shared processors 0–3 with 40
busy loops under ADR-0382 decision (7).

### Rebase trial in Nashi

The trial used the Nashi item worktree and its actual object store, history,
Git configuration and merge drivers. It tried the tip of
`harness/limits-without-waiting` at `f62c9ed88b` on main at `c28fe28594`.
After excluding patch-equivalent commits, the trial found 13 replay candidates. Every sample attempted
`67ab0e2a4e` (Leave waits for a processor out of build and test limits) first
and stopped at its conflict, before the other 12 commits. The sandbox mounted
the worktree's Git metadata read-only, so the trial put its temporary bare
repository under the item worktree's `.build` directory.

Within each condition, the trial alternated the original code at
`d413050a0f` and the processor-budget version at `243a08ddc9`. Whole-trial
times include Python startup and cleanup. Per-command values were measured
around `Repository.git` using a monotonic clock and the change in
`RUSAGE_CHILDREN` user plus system time, including the Git command's
waited-for descendants.

| Trial or command | Unconfined elapsed / CPU | Confined elapsed / CPU |
| --- | ---: | ---: |
| Original trial | 5.692 / 1.199 | 14.383 / 1.173 |
| Original `git merge-tree` | 4.936 / 1.040 | 12.880 / 1.018 |
| Trial with processor budget | 4.751 / 1.186 | 10.038 / 1.222 |
| Processor-budget `git merge-tree` | 3.777 / 1.015 | 8.707 / 0.998 |

`git merge-tree` dominated both elapsed and CPU time in every sample. A separate
Git trace of the same conflict recorded two calls to `tools/appends-merge`
inside `git merge-tree`. The seven
`git config` calls combined took at most 0.32 seconds elapsed in any sample,
`git rev-list` at most 0.27, both `git rev-parse` calls combined at most 0.11,
and `git init` at most 0.06. The trial stopped before listing tree entries or
writing a replayed commit. The one-minute host load ranged from 73.8 to 146.8
during the unconfined samples and 146.8 to 195.0 during the confined samples.
The original trial took up to 15.0 elapsed seconds under confinement. This
workload did not reproduce the recorded 30-second trial timeouts.

### Declaration comparison commands

| Workload | Unconfined elapsed / CPU | Confined elapsed / CPU |
| --- | ---: | ---: |
| Git source diff with no changed sources | 0.0078 / 0.0036 | 0.0340 / 0.0032 |
| Git recursive Sources tree listing | 0.0078 / 0.0059 | 0.0658 / 0.0047 |
| Built Swift declaration reader over the top-level UIKit Swift sources | 1.7172 / 1.6879 | 19.8450 / 1.9133 |

The one-minute host load was 17.7–18.2 during these measurements. The Swift
reader took the longest. Its smallest elapsed time increased more than
elevenfold under confinement, while its smallest CPU time grew by 0.23 seconds.
