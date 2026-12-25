<!-- SPDX-License-Identifier: Apache-2.0 -->
# Landings that bring the same declaration, version 1

`harness/landing_clashes.py` keeps two item branches from each spending a
test hour on a declaration both bring (ADR-0343). It reads Swift files
under `Sources/` and `api-docs/*.json`, both by `git show`, and never a
probe, a golden or the holdout.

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

## Records and the wait

After its first rebase and before `make check`, `harness/land` computes
what its branch brings. A landing that brings something writes
`.git/nashi-landing/<slug>.json` in the root repository,
`{"version":1,"item":<id>,"declarations":[<declaration>]}`, and holds an
exclusive `flock` on it until the fast-forward or the end of its process.
A `<declaration>` is `{"name","kind","modules","areas","files"}`. Records
are written and read under `.git/nashi-landing.lock`, so of two landings
only the later one sees the other, and no two wait for each other. An
unlocked record is left by a dead landing and is removed.

A landing that shares a key with an earlier live record waits until that
lock is free, at most 7200 seconds for all of them together
(`NASHI_LANDING_CLASH_WAIT_S`, 1 to 7200, shortens it), then rebases again
and goes on. It runs no build and no test while it waits. It writes what it
waits for to the run's `log` and to standard error. A record that cannot be
read, a missing reader or a failed command ends the landing with `error`.
A source file or an `api-docs` document of the branch or of `main` that does
not parse leaves the comparison out, since `make check` judges that tip; the
result says so in `clash_unread`.

The reader is `.build/debug/swift-decls` of the item's worktree, else of the
root checkout. It is needed only where a Swift file under `Sources/`
changed.

## What the workers are told

The landing result of a landing that waited has `clash_wait_s` and
`clashes`, a list of
`{"item","ended":<boolean>,"declarations":[<declaration>]}`; `ended` is
false when the wait ran out. `declarations` are the shared ones as the
other item brings them. The flow keeps the notice in
`harness/state/clashes/<slug>.txt` until the item's implementer has answered
a task that holds it, or the item lands.

The first Work task of a run lists what every other item branch checked out
under `.worktrees/` brings, as information. A branch whose declarations
cannot be read is named with the reason. A list above 4096 bytes is a file
in `harness/state/task-inputs/`.
