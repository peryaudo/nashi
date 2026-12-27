<!-- SPDX-License-Identifier: Apache-2.0 -->
# The first build of a fresh worktree

PROMPT.md §4.8, ADR-0357, ADR-0358, ADR-0363, ADR-0364. The code is `harness/first_build.py`
and `harness/work_build.py`; `harness/tests/test_first_build.py` compares what a
copied build does with what a full build does, and what the real steps of the
frameworks' units make at two paths.

## The kept builds

The root checkout holds one build of each kind ([build-kinds.md](build-kinds.md)):
`full` in `harness/state/first-build/` and `work` in `harness/state/first-build-work/`.
The first build of a kind in a worktree copies the kept build of that kind and never
the other. Each holds:

- `manifest.json`, of the full build version 1: `{"version": 1, "origin": <worktree it was made in>,
  "commit": <commit of main>, "toolchain": <digest>, "files": {<path>: <entry>}}`.
  A path is below `.build/nashi-target`. An entry is
  `{"sha256": <digest>, "mode": <permissions>}`, `{"link": <target>}` or
  `{"dir": true}`. The toolchain digest is that of the tools of a unit's inputs
  without the files of the repository ([target-reuse.md](target-reuse.md)).
  That of the work build is version 2 and has two keys more: `"kind": "work"` and
  `"compilers": {"full": <digest>, "work": <digest>}`, Nashi's compiler with and
  without assertions.
- `files/<path>`, each regular file.

The store of the full build may hold `made.json` beside the manifest, version 1:
`{"version": 1, "manifest": <sha256 of manifest.json>, "from": {<kind of input>: <digest>},
"at": <time the build began>}`. It is what `made-from.json` of the landing's target said, without
`manifest`: `{"version": 1, "from": ..., "at": ...}`, which `tools/build` writes after a build of
kind `full` under `NASHI_EVERY_UNIT` that made every unit and kept none. Without it the kept
build serves fresh worktrees and no check.

It holds the outputs of the units and their records, what a link of an output
points at beside them (the objc4 runtime), and the `.nashi-*` file by which a
build script knows its own directory. It holds no `.swiftsourceinfo`, no final
`flags.json`, no `all-made`, and nothing of a probe run: no stage, no probe, no
result, and neither ProbeKit nor the probe host, which every build makes anew.
The package's build is not kept either (ADR-0358).

## Keeping the full build

`harness/land`, after the fast-forward, when the build it saw succeed is that of
main's new commit, runs `tools/build --keep-first-build <when the landing began>`
in the item's worktree, under the lock of main. It keeps only if every unit has
its record and outputs whole, `all-made` is there, and every record was written
since the landing began: a build of a worker, or one of a Work step's kind, which
keeps units, is never kept. A file other than `flags.json` and the symbol graphs
that holds the worktree's path keeps nothing. The new build is written beside the
old one and renamed into place. Nothing of this fails a landing; its report says
what happened (`first_build`, [land-result.md](land-result.md)).

A target that holds `taken.json` keeps nothing: its build was taken from the kept one.

## A check that takes the kept build

`harness/land` runs `make check`, and its later build of a rebased tip, with `NASHI_KEPT_BUILD`
set to the item's worktree. `tools/build` of that worktree, under `NASHI_EVERY_UNIT=1` and in kind
`full`, then takes the kept full build in its build step, `--build-tests`, when all of the
following holds, and otherwise makes every unit as before. A variable that names another directory asks for nothing, so that the scratch
trees of the self-tests, the nightly and the replays of `harness/failure-origin` take nothing.

- `made.json` is that of the manifest beside it, and `at` is at most 86400 s ago.
- Its `from` equals that of the worktree, computed then. Each of these is compared as a whole:

  | kind of input | what its digest covers |
  |---|---|
  | `files` | every file and link below `Sources/`, `ThirdParty/` and `toolchain/`, tracked or not, and `tools/build`, `tools/build-harfbuzz`, `harness/limited`, `harness/env.sh`, `harness/build_kind.py`, `build_units.py`, `checkout_env.py`, `compiler_threads.py`, `first_build.py`, `relocation.py` and `target_modules.py`; their commands and flags are written there |
  | `compilers` | Nashi's and the official toolchain, by name, size and time of each file |
  | `system packages` | the same of `/var/lib/dpkg/status` |
  | `commands` | where `swiftc`, `clang`, `c++`, `ar`, `pkg-config`, `ccache` and `python3` are found on `PATH` |
  | `environment` | `PATH`, the variables of [target-reuse.md](target-reuse.md) and the others of `BUILD_VARIABLES` in `tools/build`, with the worktree's path written the same for every worktree |

  In `PATH`, `LD_LIBRARY_PATH` and the search paths of [target-reuse.md](target-reuse.md) an
  entry that stands twice counts once, here and in the toolchain's digest: a shell that reads
  `harness/env.sh` again repeats one.

  A tree that is a link, a link out of the three trees, an entry that is no file, link or
  directory, or a compiler that cannot be told compares with nothing.
- The toolchain of the manifest is the worktree's, and every file has its digest.

The copy replaces all the units of the target; the stage of probes and the tree's kind stay, and
ProbeKit and the probes are built anew. The ordinary steps then run over it without
`NASHI_EVERY_UNIT`, as a second guard: if a unit is made, the taken build is given up and every
unit is made. The units of two builds are never mixed. A taken target has `all-made`, so that the
later builds of the same check, of the probes among them, make nothing and judge nothing anew,
and `taken.json` (`{"version": 1, "commit", "from", "at"}`); the build step of a later check that
asks when `from` or the age no longer holds, and any check that does not ask, makes every unit
again.

`tools/build` says on standard error `tools/build: took the kept build of <commit>; no unit of the
Nashi target was made`, also in the build step of a later check that uses what an earlier one
took, `tools/check` prints the line, and the landing's report has `kept_build`
([land-result.md](land-result.md)). Why a build is not taken stands in the build's log.

The nightly reads no kept build. A landing that changes a script of the build, or anything else
in the table, makes every unit.

Measured on 2026-12-25 (32 CPUs, load average 50 to 70), one run each of the landing's build
command, `tools/build --build-tests` under `NASHI_EVERY_UNIT=1`, in the worktree of a harness
item whose package was already built, with a kept store in a temporary directory; neither run was
part of a landing:

| | wall seconds | units of the target made |
|---|---|---|
| before: every unit made | 1594 | every one |
| after: the kept build taken | 14 | none |

## The work build

The dispatcher, not `harness/land`, makes it, so that no landing takes longer. After
a tick's other work it runs `harness/work_build.py` when main's committed tip is not
the one of the last build, or a day has passed since it: one at a time, always for the
newest tip, at `nice -n 19` and the idle I/O class, with half the CPUs. The script
brings the checkout `.worktrees/_work-build`, which nothing else uses, to that tip and
runs `tools/build --make-work-build` there: step 2 alone, in kind `work`, then the
units are kept. That checkout keeps its units from one time to the next by their
digests ([target-reuse.md](target-reuse.md)). It makes every unit again once a day and
whenever the tools of a unit change (`harness/state/work-build.json`: `{"version": 1,
"tools": <digest>, "full_at": <time>}`); a unit whose interface then differs is named
in `interface_differences` and goes to the planner. A build of an item's worktree is
never kept, and no probe runs in this checkout.

A run that has begun finishes for the tip it began with, also when main moves
meanwhile; then the newest tip is due. Full CPUs neither end it nor keep a due one
from starting. A pause of the dispatcher, short disk space, a stop or a restart of it
end the build and all it started, and so does an item that finds no room for want of
memory (`memory_short` of `tools/load`), and it does not start while that memory is
short. It is made again afterwards. It holds up no item's start, since its processor
time does not count as busy (below). A build that was not kept
is not tried again before main moves; the dispatcher's event `work-build-ended` says
why, and the planner is told once for each reason. Where only `full` can be built,
nothing is made.

A kept build holds no worktree's path. Without optimization the compiler adds checks
that name the header of an imported declaration, so a work build has the assert
configuration of the full one (`build_kind.compile_options`).

### The run's processor time

`tools/load` takes the processor time of the run off the busy CPUs before it decides
about room. It prints `cpu_busy` as the whole and the run's part as `work_build`; the
profiler's page shows the whole. The `nice` column of `/proc/stat` is not used: runs
of items of lower priority are in it too ([run-priority.md](run-priority.md)).

The time is that of `harness/work_build.py` and all it starts, those that have ended
among them: the script is a subreaper, and `harness/work_cpu.py` adds up the own time
and the waited-for children's time of it and each descendant in `/proc/<pid>/stat`.
Every 2 s and at the end of the build it writes `harness/state/work-build-cpu.json`,
replaced as a whole:

`{"version": 1, "pid": <the script's>, "start": <its start time in /proc/<pid>/stat>,
"intervals": [[<from>, <to>, <processor seconds>], ...]}`

`from` and `to` are Unix seconds. Intervals of the last 20 minutes are held, also those of
an earlier run. With the profiler's samples, `tools/load` takes the seconds of the
intervals that lie in the time the samples cover, each spread evenly over its
interval. Without them it reads the time of the recorded process before and after its
own look at `/proc/stat`. What it cannot read, a malformed record among it, counts as
busy, and so does what the run used since its last interval.

### A run on a full machine

On 2026-12-25 the dispatcher's side of `harness/work_build.py` (`WorkBuild`) made one run
in an item's worktree, on 32 CPUs that other work filled: no loops were added. `/proc/stat`
showed 99.9 % busy in the 10 s before it, and during it 99.3 % on average (213 samples of
5 s, 81.0 to 100.0 %). The run made every unit, as its checkout was new. It took 1071 s
and 545 processor seconds, and its event was `work-build-ended` with `kept` true, for main
at `803ce83d15`. `tools/load` showed 0.2 to 8.7 % of the CPUs as the run's in its looks
once a minute.

## Copying

`tools/build`, before step 2, in a worktree whose `.build/nashi-target` of the kind
asked for holds neither units nor records, unless `NASHI_EVERY_UNIT` is set, which the checks and the nightly
set. Every file is read, compared with its digest and written anew: no link to the
kept build, hard or symbolic, is made. `flags.json` and the symbol graphs get the
worktree's path, and their records the digests of that. The copy is made in
`.build/nashi-target.first` and moved into the target when it is whole, the
records last. A probe run's `stage/`, `probes/` and `ProbeKit/` may be there
before (`tools/conform` of one area stages its probes before it builds), and stay.

Then the build goes on as after any change: `flags.json` is absent, so no
modification time decides, and each unit's record is compared with digests of the
worktree's own sources.

Everything is made, and the log says why, when no build of the kind is kept, its manifest
or a file is missing or not as named, its toolchain or a compiler is another, or
anything else fails. A kept build that is older than main's tip is copied, and the
digests make the rest. A new kept build that replaces one during a copy removes or
changes a file the copy has yet to read, so the digests catch it. No item waits for a
kept build. `make check`, landings, the nightly, the replays of `harness/failure-origin`
and every run that writes a record build `full` with no kept build of kind `work`.
The checks set `NASHI_EVERY_UNIT`, and of them only that of a landing reads a kept build, as above.
