<!-- SPDX-License-Identifier: Apache-2.0 -->
# The two kinds of build of the Nashi target (ADR-0360)

| Kind | Compiler | Swift modules of the target | Who builds it |
|---|---|---|---|
| `full` | `$NASHI_TOOLCHAIN_DIR/build`, with assertions | `-O` | `make check`, landings, the nightly, the replays of `harness/failure-origin`, every run that writes a record, and every step but Work |
| `work` | `$NASHI_TOOLCHAIN_DIR/build-noassert`, `LLVM_ENABLE_ASSERTIONS=FALSE` | `-Onone -assert-config Release`; `CoreGraphics`, whose loops go over pixels, `-O -assert-config Release` (`WORK_OPTIMIZED` of `harness/build_kind.py`, ADR-0385) | the implementer's steps |

`NASHI_BUILD_KIND` asks for a kind: `full`, `work`, or unset or empty for `full`. Another value
ends `tools/build` with status 2. `harness/agent-run` sets `work` for the implementer and `full`
for every other session. `tools/check`, `harness/land`, `tools/nightly`, `harness/failure-origin`
and the writing modes of `tools/conform` set `full`.
`harness/overfit-check`, which the flow runs before a Review, sets `work` where the worktree has a
tree of it ([item-result.md](item-result.md)).

`work` is made only when `toolchain/build --work-usable` ends with status 0: both compilers are good (`toolchain/build`, "The last good build") and
were built from the same sources; else the build is `full` and says why. The second compiler is
made by `toolchain/build --without-assertions`, from the same pins, patches and options, in a build
directory of its own with its own log, record and kept copies; it is no part of the product. A
change of the patch series needs both builds again. `ThirdParty` and the package are built as before.

The kind stays part of what a unit is made from, the optimized ones too: its compiler and its
command differ, so no `full` build takes a unit of a `work` build.

## A probe that runs out of its time

A time measured on a `work` build says nothing about a check. Beside a public probe that ends with
`timeout` on one, `tools/conform` says so and gives the command that judges it,
`NASHI_BUILD_KIND=full make conform FILTER=<Module>/<Area>/<probe>`. The verdict and the limit are
the same in both kinds.

## Which kind an item begins with

An item's start builds the kind of its first Work step (`WORK_BUILD` of
`harness/flow_common.py`): `work` for an area or fix item; `full` for a baseline item,
which has no Work step, and for an app or fuzz item, which first runs its command. A
tree of kind `full` is made when a step asks for it, as the authors and the reviewer
may. The first build of either kind in a worktree copies the kept build of that kind
([first-build.md](first-build.md)).

## Which kind was built

The log of `tools/build` begins with `tools/build: <kind> build` and, when `work` was asked for and
not made, the reason. The last line says the same for a `work` build and for that case, and
`--json` answers `kind`.

## Trees

Each kind has a target tree of its own. The one in use is `.build/nashi-target`, which holds its
kind in the file `kind`; the other lies beside it as `.build/nashi-target-<kind>`. `tools/build`
renames them under its lock before it builds, so the paths in records and `flags.json` stand.
`.build/nashi-target/stage`, the probes `tools/conform` stages to be built, goes with the path. A
tree without `kind` is `full`. A link, a file in a tree's place, an unreadable marker or a tree in
the way ends the build with status 3 and is left as it is.

## Probe runs

What one kind of build left in `.build/conform` is read by no run of the other. Each kind has its
own list of probes that do not compile (`excluded.json`, `excluded-work.json`) and its own record
shared between worktrees. `results-kind`, beside the results that are judged, holds the kind that
wrote them; a run of the other kind first empties them and forgets the session's runs of both
builds. Where both builds run, one runner does so before the other begins.

## A check that fails

When a public probe fails `tools/check` (`FAIL`, `TRAP` or `NO_GOLDEN`) or `check-suites` names a
failed case, and a `work` build can be made, the failed areas and cases run once more with it.
What that run shows passing fails by the kind of build and is named, one line each:

```
make check: passes with the build of a Work step: <Module>/<Area>/<probe> | <module.Class.method> | <Suite>/<test>
```

A run that judges nothing gives `make check: not told apart by the kind of build: <reason>`. Holdout
probes run in no Work step and are never named. The tree of the `full` build is put back.
