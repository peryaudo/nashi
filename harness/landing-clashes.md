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
states, with its limit of 30 seconds. A stop that needs a worker by the rule
there is a conflict. A stop in record files or judged files alone is none.
A trial that cannot be made or passes its limit, also because the earlier tip
does not itself replay onto that main, makes nobody wait; the result says why
in `clash_trial_failed`.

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
standard error. A record that cannot be read, a missing reader or a failed
command ends the landing with `error`. A source file or an `api-docs`
document of the branch or of `main` that does not parse leaves the comparison
of declarations out, since `make check` judges that tip; the result says so in
`clash_unread`.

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
