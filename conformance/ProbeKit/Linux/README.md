<!-- SPDX-License-Identifier: Apache-2.0 -->
# The Linux probe runner

The Linux side of a probe (PROMPT.md §7.1): the same sources the oracle builds for the simulator
are built here against Nashi and run, and each probe gets the result document the comparator
judges against its golden. `tools/conform` starts the runner; nothing else does.

This file is the one statement of what the runner shares with anything else
(`.claude/agents/nashi-implementer.md` R51): what
`tools/conform` may expect of a run, and the protocol between `runner.py` and the host. What it
does not state is cited: the result document and where a result lies are the contract of
`tools/comparator/README.md` ("Documents", "Where things are"), `schema` 1; the table of probes is
the one in the docstring of `tools/gen-registry`, format 2; the build is asked of
`tools/build --json`, whose answer and exit statuses that tool documents.

| Convention | Sections | Version |
|---|---|---|
| Host protocol | "Plan", "Journal", "Output", "Exit statuses of the host" | `plan` 2 |

## Files

| File | What it is |
|---|---|
| `runner.py` | the run: stage, build, self-check, launches, result documents |
| `Host/main.swift` | the host, the target `ProbeHost` of `Package.swift` |
| `Stage/` | the stage, the target `ProbeStage`: the module the probes are compiled in, apart from the host, so that no declaration of a probe meets one of the host. Git keeps `Stage.swift`, which lets the package build without a stage; everything else there is the copies of one run, written and taken away by `runner.py` |
| `SelfProbes/` | the runner's own probes, module `ProbeKitSelfTest`, staged with every build |
| `test_runner.py` | tests of `runner.py` and of its use by `tools/conform`, against stand-ins for the gateway and the host; run by `tools/conform --selftest`, and so by `make check` |
| `test_modules.py`, `test_session.py`, `test_filter.py` | the same for a run of some modules ("Modules"), for the runs of one session ("Sessions"), and for a run under a filter ("Filters") |
| `test_pending.py` | the same for what a change of the package does to the list of probes that do not compile ("What a run does"), against manifests that the real SwiftPM reads |
| `test_limits.py` | the same for a build that a signal or the memory limit ended ("Builds that are ended") and for a run built in parts ("Parts"), and tests of the real `harness/limited` against what those two sections say of it |
| `test_at_once.py`, `test_same_as_serial.py`, `test_same_as_serial_filters.py` | the same for the parts built and run at once ("At once"), each run at once held to the serial run of the same tree, and for the runs of both builds at once in `tools/conform`; apart, so that the self-test runs them at once |
| `test_checks_first.py` | tests of the type-check before a part's first build and of the parts whose probes several hosts run |
| `parttimes.py`, `test_parttimes.py` | the times of a run's parts ("Times") and their tests, with those of the order of the parts and of the limit on the parts that compile at once |
| `test_shared.py` | the same for the record that the worktrees of one repository share ("Shared with other worktrees"): a fresh worktree with several hundred probes that do not compile, a probe whose source changed since the record, and the record, its directory and its lock as entries that cannot be used |
| `test_settles.py` | the same for the type-check after a failed build ("The type-check after a failed build"): a run in parts with 1,000 probes that do not compile and a build that names about five a failed build, from nothing, after a change of the package and from the shared record, at once as serially, probes whose errors only the builds find with one type-check a part, a failed job of few primary sources with its outputs among its arguments, and frontends that fail, are ended, or are of no source of the stage |
| `test_build_daemon.py` | runs the tests of tools/build itself that start no compiler (`tools/build --self-test`): the three steps of a build and its answer ("Builds that are ended"). Those that build with Nashi's compilers are run by the daemon itself, as a part of the second step of the first good build of its life |
| `target.py` | the third step of a build: ProbeKit's core, a stage of the self-probes, and the host for the Nashi target, and the self-probes run in that host ("The Nashi target"). Started by tools/build alone |
| `test_watchdog.py` | tests of the time the real host counts for a probe ("The time of a probe"): the host built with the toolchain, and probes that are busy, sleep or are blocked on a processor busy processes keep them off; run by `tools/conform --selftest`, and so by `make check` |
| `test_target.py` | tests of `target.py` against stand-ins for Nashi's compiler and for the host it writes; run by `tools/conform --selftest`, and so by `make check` |

## When it runs

`tools/conform` runs the probes before it judges, in every mode, unless `--root` or `--results`
says that the results come from somewhere else. A plain run builds and runs the public probes
under the filter, and the holdout's too with `--holdout` ("Filters"); `--ratchet`,
`--verify-judges`, a run without a filter, and `--gate` build and run every
probe, of both sets where the mode judges both. The comparator then judges the directory the run
wrote, in place of `.build/conform/results`. With `--modules` the run is for the modules a change
reaches ("Modules"), and in a session a run that was already made is not made again ("Sessions").

## What a run does

1. Takes the lock `.build/conform/runner.lock`, which `tools/conform` holds until it has judged.
2. Reads the time zone of `oracle/ORACLE_ENV.json`, the class names of `api-docs/*.json` (symbols
   of kind `class`; without an `api-docs` or a `<Module>.json` there is none, and ProbeKit stops
   every probe that takes a snapshot), and the table of the whole tree from `tools/gen-registry`.
3. Removes the results of the probes it is about to run, so that no result outlives the run that
   was to replace it.
4. Stages the probes of the build with the runner's own probes: every public probe of the tree,
   or under a filter the public probes under it ("Filters"), and the holdout probes of the same
   reach only when the run is to run them. It copies each source into `Stage/` and has
   `tools/gen-registry` write the table of exactly those copies. The bytes copied are the bytes
   hashed for `source_sha256`. Whatever else lies in the stage is removed.
5. Asks tools/build for a build. When it fails, every probe with an error diagnostic in its
   staged source or in its row of the table is `build_error` with those diagnostics; when it
   names any, the stage is type-checked with the command line of the build's failed job, and
   every probe that type-check names an error in is `build_error` as well ("The type-check after
   a failed build"). The build is asked for again without them, within the budget of builds stated below. When the compiler places the errors in no
   probe (a declaration of a probe that meets one outside its file, an error of the linker), the
   build is asked for with the runner's own probes alone: if that fails too, the failure is not
   the probes' and ends the run; otherwise the probe that causes it is searched for by halving
   (the last probe, in id order, of the shortest run of probes with which the build fails) and
   is `build_error`. When the compiler crashed and its stack dump names staged probes, these are
   built alone first; if that build fails as well, the search is among them only. The diagnostics are those tools/build lists; when it lists no error
   for a failed build, they are read from the log it names, without the colors the compiler
   gives them where the terminal type allows, which the daemon's list does not see through.
   A failure with no source diagnostic carries the failing command's output, including an
   assertion and the `While` stack-dump context when the compiler aborts. The budget stop
   includes the first failed build's diagnostic. Diagnostics that may name a holdout probe
   are kept in a sealed build-failure report and shown by area and report path.
   A build that a signal or the memory limit of its scope ended is none of these: it is asked
   for again, and nothing it said is taken for a diagnostic ("Builds that are ended"). A run of
   more probes than one build holds does steps 4 to 7 once for each of its parts ("Parts").
6. Runs the self-check (below).
7. Launches the host for the probes to run, in id order, at most 500 to a launch. A probe that
   ends the host takes no other probe with it: the host is launched again for the probes the
   launch did not settle. What a probe left behind when it returned (a block on the main queue,
   a thread) may end the host later, so a host that ends in a probe that was not the first of
   its launch settles nothing about that probe: the next launch starts with it, and only a probe
   the host ends in at the head of a launch is a `trap` or a `crash`. A host that ends between
   two probes is launched again for the rest; the probes it had finished keep their documents.
8. Writes the result document of every probe it was to run.
9. Takes the stage away again, also when the run stopped or was ended by SIGTERM, so that no
   other build of the package compiles a probe.

A probe known not to compile is not found again by failed builds while what it was found on is
as it was. `excluded.json` keeps for each such probe its diagnostics and a signature of what it
was found on: for an error the compiler placed in the probe (in its source or in its row of the
table), the probe's own source and what it reaches of the package (below); for a probe found by
halving, whose error lies in no probe, all of the package and every probe source of that build.
A probe found in a build under a filter is kept
with the filter, and the finding holds for the builds under that filter and under the narrower
ones ("Filters"). The list also keeps one signature of the whole
tree, the package and every probe of both sets, and one of the probes alone. A list that cannot
be read or is of another format is ignored, said so, and written again.

The package is `Package.swift`, `Sources/`, `ThirdParty/`, `toolchain/`, ProbeKit, the host, the
runner's own probes, `runner.py` and `tools/build`; files by path, size, and modification time,
which is what the build goes by. A change to the tools that produce diagnostics also means
that the earlier exclusions have to be found again. What a probe reaches of it is told from the targets of the manifest as SwiftPM reads it
(`swift package dump-package`; the text of the manifest is not scanned): the targets the target
at `Stage/` depends on, directly or not, are the modules a probe can be compiled against, each
with the files below its directory. A source can use such a module only by naming it, or through
a module that does, so a probe reaches the targets whose name occurs anywhere in its bytes (as
the target is named, or as the compiler spells its module), the targets those depend on, the
targets the generated files of the stage name (ProbeKit), and everything of the package that
lies in the directory of no such target (the manifest, the toolchain, the host). Nothing is read
out of the probe's Swift: a name in a comment counts, and the probe then only reaches more. A
change below `Sources/Combine` is therefore no change of what a probe was found on whose source
does not hold the word `Combine`, and its entry is kept; a probe of Combine holds it in its
function's name. In a tree without a manifest, or when SwiftPM does not give the targets or none
lies at the stage (said on standard error), every probe reaches all of the package.

The build stops at the first sources it cannot compile, so one failed build names some of the
probes that do not compile and not all of them, and how many it names depends on how its jobs
were scheduled; the type-check that follows it names the rest whose errors a type-check finds
("The type-check after a failed build").

**A module the build lacks.** A frontend suppresses diagnostics after the first fatal import
it cannot resolve, so one build names one probe of a job, and a type-check one of each frontend,
however many probes import the module. When a build says of a probe `no such module 'X'`, every other staged probe with a line
`import X` or `import func X.name` (or another kind of declaration; `@preconcurrency` may stand
before either) and no `#if` is `build_error` with it, with that
error at its own line: the sources of one build are compiled with the same modules.

The runner therefore builds again for as long as a failed build leaves out a
probe that was staged, and writes `excluded.json` after every failed build, so a run that is
stopped keeps what it found. After every failed build it prints one line on standard error with
the number of builds asked for and the number of probes left out so far, and no name.

What a run does with a probe of the list depends on what has changed since the list was written:

- Nothing in the tree, or nothing but a part of the package that the probe does not reach (no
  probe of either set has changed, and the probe's own signature still fits): the probe is not
  staged and is `build_error` with the diagnostics kept,
  whether the run that found it built the holdout or not. A run with `--holdout` after one
  without it, or the reverse, has no failed build for what either found, except for a probe
  found by halving, which is of the build it was found in: a run that builds another set, or
  the probes under another filter, stages it and finds it for its own build, and the list then
  keeps both findings, so neither run searches again while nothing changes.
- Other probes only (one was edited, added, or removed; the probe's own signature still fits):
  the first build of the run stages the probe with every other, so a build that succeeds says of
  all of them that they compile, and they run. When that build fails, the probes of the list
  that it did not name stay left out with the diagnostics kept, and the next build is without
  them: one failed build in place of one for every few probes. A second line on standard error
  gives their number. This is the one place where the list decides for a probe that no build of
  the run named: a probe whose error was placed in its own source, and which compiles again only
  because of a declaration in another probe's file, stays `build_error` until its source or the
  package changes, unless that first build succeeds.
- The probe's own source, or what it reaches of the package, or for a probe found by halving
  anything of the package or any probe of the build: the probe is tried again, and it is never
  `build_error` on what the earlier run found, so the list hides no probe that such a change
  lets compile. How it is tried depends on how many such probes the build has:
  - At most 25 (about what one batch of the compiler takes), or when they are all the build has:
    none is left out before a build of all has named it. The first build stages each where every
    probe lies. When that build fails and names probes, the ones still to be tried are staged
    first from then on, once in a run (`Stage/again/`, and `again_` in place of `held_` for a
    holdout probe): the compiler was seen to take the sources in the order of their paths, 25 to
    a job, and to name the errors of the jobs that ran, so they are named about 50 to a failed
    build wherever they lie in the tree (measured once on the 6,018 public probes of cycle 14,
    181 of which do not compile: 25 failed builds from nothing, 6 this way). One that no build
    names is in the build that succeeds, and runs.
  - More: they are staged first from the first build of all on, and each failed build leaves out
    the ones it names, as above. The Swift driver splits the sources of a module into consecutive
    batches, in the order of their paths, of at most 25 sources and no fewer batches than it has
    CPUs (`numberOfBatchPartitions` of swift-driver, Apple's official OSS), a failed batch names
    the errors of all of its sources, and the build starts no batch once one has failed. So the
    first batches of a build of all hold the probes staged first and no other, and a failed
    build names those of the batch that failed first and of any that ended with it: 25 to a
    batch in a part of 25 sources for every CPU or more, fewer in a smaller part, whose batches
    are smaller. A stage of those probes alone, as runs built them until cycle 66, has batches
    of one or two sources on a machine of 32 CPUs, and a failed build names that many: the 729
    probes that a change of a file under `Sources/Foundation` or of ProbeKit sends back took
    more than the 200 builds of the budget that way (requests `000006`, `000007`, `000009`, and
    `000012` of the merge queue). Measured on the 11,775 public probes of Foundation in 23
    parts, 1,104 of which do not compile, after a change of a file of ProbeKit: built apart,
    the run stopped after 200 builds and 947 seconds with 910 of them found; this way it ended
    after 98 builds in 955 seconds (75 failed, 276 seconds; 23 succeeded, 439 seconds), as many
    builds as the run before it took to find them from a list of another tree, with the same
    1,104 left out. None of these probes is left out on what an earlier run found or on what a
    build of other probes found: each is left out when a build of all of its run names it, so
    its verdict is that of a run that finds every probe again.

  A line on standard error gives the number staged first, and no name. A build
  that fails without an error placed in a probe (the search by halving) moves none.

A probe that a run of this or another worktree of the repository found not to compile with the
source it has now is tried as in the last case too, when `excluded.json` says nothing of it
("Shared with other worktrees").

A run that does not build the holdout keeps what the list says of a holdout probe while that
probe's own signature fits or nothing in the tree has changed; otherwise it keeps only the id,
and the next run that builds the probe tries it again as in the last case. So does a run under
a filter with the probes outside it ("Filters"). Such a run writes the signature of the tree as
it is now without having built those probes, so when a probe of the tree has changed it marks
the entries it keeps for them (`carried`), and the next run that builds a marked probe treats it
as in the second case, whatever the signature of the tree says by then: the first build stages
it, and it stays left out only when that build fails. A probe that only a change of another
probe lets compile is therefore found to compile by the next run that builds it, with or
without a run under a filter in between.

A change the signatures do not see (a system library found through `pkg-config`, a file whose
name begins with a dot, an edit that keeps size and modification time, a member that a module
adds to a type of another one and that a probe uses without its source holding the module's
name, which the compiler allows once another file of the stage imports the module) leaves the
list as it is; removing `excluded.json` makes the next run find every probe again.

Under `NASHI_BUILD_KIND=work` the list is `excluded-work.json` and the shared record that of its
own name, and a run of the other kind of build than the last one empties the results first
(`harness/build-kinds.md`): what is said of `excluded.json` here holds for each list.

`excluded.json` is `{"cache": 3, "signature", "sources", "probes", "found", "earlier", "carried"}`: `signature` is that
of the tree the list was written for, `sources` that of its probes of both sets without the
package, `probes` maps the id of each probe found not to compile to
its diagnostics, `found` maps the same ids to what each was found on (a signature; for a probe
found under a filter, the signature, ` under `, and the filter; the findings of several builds
with ` | ` between them), and `earlier`
lists the ids that an earlier run found on something that has changed and that no build has
settled since: the probes of a run that was stopped before it got to them, and holdout probes
as said above. `carried` lists the ids of the entries that a run which did not build their
probes kept through a change of the tree, as said above; an entry leaves it when a build
settles it. A list without `earlier` or `carried` has none. A probe that has left the tree
leaves the list.
A list of the format before, `{"cache": 2}` with the same members but `sources`, is read as one
whose probes have changed, and its entries were found on signatures of all of the package, which
no probe has now where the manifest gives the targets: the first run after the change of format
tries each again. A list of the format before that, `{"cache": 1, "signature", "probes"}` with or
without `earlier`, says of no probe what it was found on: its ids are read as `earlier`, so the
first run tries each again as well, and does not start from nothing.

One run asks for at most 400 builds of its search for the probes that do not compile, beside the
first build of each part ("Parts"; a run of one build has one part), and for none of them once
3600 seconds have passed since it asked for the first; a build already asked for is waited for.
Every build after the first of its part counts toward the 400, the ones of a search by halving
among them; the first build of a part counts toward neither bound, since it searches for nothing,
and is never stopped by one. Every build of the search counts toward the seconds, the ones that
succeed too, since none of them ends the run; the build that does is the last one asked for, so
the time it takes on a large tree stops no run. The probes to try again cost about one failed
build for every batch of the compiler they fill, so the seconds bound a run that does not get on.
A run that needs more ends with status 3 and a message that gives the builds of parts and the
builds of the search apart, the seconds, the number of probes left out so far, and both limits.
The next run goes on from the probes the stopped one kept, as said above. The budget bounds what
a cause shared by many probes costs (a ProbeKit name every probe calls, say, would otherwise take
one build for every few probes, with `runner.lock` and the merge queue held); it is not a limit on
how many probes may fail to compile. A run that used it up has judged nothing and is never taken
as passed, and neither limit is raised to let one through: the number of such probes grows with
every baseline area, so a higher limit is reached again. What such a run needs is fewer builds, as
many as its parts ask for and not as its probes that do not compile ("The type-check after a
failed build").

A run in parts has the one budget for all of its parts together. The number of its parts is not
bounded and takes nothing from the builds of the search: the first build of each part counted
toward the bound until the full run of 2026-12-22 had 163 parts, which left the search that much
less and stopped the nightly of that day. Its seconds are likewise those of finding probes that do
not compile: while no build of the run has failed they start again with the first build of each
part, and from the first failed build on they run from the first build of the part that build was
of to the end of the run, through the probes that are run meanwhile. So a run whose builds all
succeed is stopped by neither limit. A build that was ended and is asked for again is a build of
the search, also when it was the first of its part that was ended.

### The type-check after a failed build

Why a failed build names few probes, measured on 2026-12-08 with the toolchain's SwiftPM 6.4.3,
whose build system is swift-build: a package of one module with 800 sources, 200 of which do not
compile, every fourth in path order, built with `--jobs 32`. The driver made 32 batches of 25
sources, all started at once; the build named 7 probes, those of the first batch, and no other.
swift-build stops the whole build at the first command that fails (`hadCommandFailure` of
swift-build's `BuildOperation.swift` aborts the operation unless the request asks to continue
after errors, and SwiftPM's request never does: `SwiftBuildSystem.swift` of swiftpm; the native
build system does the same through llbuild's `cancelAllJobs`, which interrupts the processes that
run), so the batches that were still running when the first one failed are interrupted and say
nothing. A failed build therefore names the probes of the batches that end with an error first,
and how many depends on the size of the batches and on which ends first: on a part of fewer than
25 sources for every CPU the batches hold one or two sources, and under load from parallel runs
batches end in an order of their own. Two runs of one tree, that of
`Foundation/ValueClasses`, named 930 and 935 probes in 200 builds, under 5 a failed build, where
the measurement on 23 parts above named about 15 (1,104 in 75 failed builds). Nothing in a later build makes up
for it: each again names about one batch's worth.

So when a failed build names probes, the runner type-checks the whole stage before it builds
again. The log of such a build holds, after `Failed frontend command:`, the command line of a
failed frontend job (swift-build prints it; `tools/build` keeps the progress `swift build` prints
out of the log, where it could split that line). The runner takes the first whose primary sources all
lie in the stage, reads the sources of the module from its file list (`-filelist`, or the stage's
sources among its arguments when it has none), and checks that each staged probe and the table
are among them; otherwise it says so on standard error and no type-check follows. It then takes
from the command line what is the job's own (`-c`, the primary sources, the outputs, the index,
the file list and the style and colors of its diagnostics). The outputs are `-o`, the file map
of the others, and every option spelled `-emit-<what>-path`, `-serialize-<what>-path` or
`-save-<what>-path`: a job of few primary sources has no file list and no file map, and the Swift
driver writes its outputs of every kind among its arguments, one for each primary source
(`FrontendJobHelpers.swift` of swift-driver). It runs it with `-typecheck`,
`-diagnostic-style llvm`, a file list of every source of the module, and as primary sources a
share of them for each of as many frontends at once as the build had CPUs (the CPUs of
`--cpus`, or all), each under `harness/limited`. The flags, the search paths and the sources are
those of the build that failed, so the errors are the compiler's on this tree and this stage;
they are placed in probes as the build's are, and every probe they name is left out as one the
build named, with the diagnostics of the type-check. A probe the build named keeps the build's
diagnostics. When the failed toolchain build reported `no such module`, the runner first runs
`-resolve-imports` with the same flags, sources, and primary shares, unless the job requests
diagnostics after a fatal error. If every frontend returns status 1 with a single source error
for a missing module, its diagnostics suffice: Swift suppresses subsequent diagnostics after this
fatal import even though `-typecheck` continues semantic analysis. Otherwise the full type-check
runs. The production-stage measurement and diagnostic equivalence tests are described in
`docs/harness/probe-typecheck-cost.md`.
Errors that only a later stage of the compiler finds (in SIL) are not type-check
errors and are found by the builds as before, and so is everything the search by halving finds.
The next build is then of what is left: it succeeds, or names what the type-check could not.
The type-check runs once a build of a part, after the first failed build that names probes and
whose log gives a job of the stage (a type-check that was ended counts): from one round to the
next the stage only loses probes, so a later type-check would name only a probe that fails once
a probe left out no longer declares what it uses, and the builds find that one as they find the
errors of SIL. A part with k probes whose errors only the builds find takes about k divided by
what a failed build names more builds, and one type-check. A
line on standard error gives the number the type-check added, and no name; its files are below
`type-check/` of the directory of `excluded.json`.

A frontend that a signal or the memory limit of its scope ended is said on standard error, and
the type-check names nothing; the builds go on as without it. A frontend that ends with status 1
and no error in a file either refuses its command line or has an error the compiler places
nowhere. Which one, the same command line says with the runner's own probe `ok` as its only
primary source, which compiles: when that too ends with 1 and no error in a file, or with another
status than 0 or 1, the command line is refused. Otherwise the error is of that frontend's share of
the sources: the share names nothing, a line on standard error gives the number of such frontends,
the others count, and the builds find the probe as any whose error is placed in no probe. A refused
command line, and a frontend that ends with another status than 0 or 1, end the run (status 3) with
a message that names the file below `type-check/` where what it said is kept. The type-check counts toward the seconds of
the budget and is no build.

Measured on `tools/conform --filter Foundation/NSURL` (632 probes, 89 of which do not compile,
all of them tried again after a change of a file of ProbeKit): before, 6 builds (5 failed) of 59
seconds, 95 seconds in all; with the type-check, 2 builds of 32 seconds with the type-check, 50
seconds in all, which named 48 probes beside the 41 of the first build; the same 452 of 632
passed, with the same output of the comparator. In `test_settles.py`, 1,000 of 1,800 probes in
12 parts that do not compile, with a build that names at most 5 a failed build: without the
type-check a budget of 40 builds finds at most 200; with it, from nothing, after a change of the
package and from the shared record alike, 24 builds, two a part, with the verdicts of a build that
names every error at once.

## Shared with other worktrees

A fresh item worktree has no `excluded.json`, and a run of it finds the probes that do not
compile from nothing: they lie among the others, and a failed build names those of the first
batches of the compiler only, a few at a time. On a tree of Foundation with 268 to 885 such
probes that took more than the 200 builds of the budget. So the runs of every
worktree of a repository share a record of what their builds named, keyed by each probe's
source: `<main>/.build/conform/conformance/holdout/shared/not-compiled-<kind>.json`, where
`<main>` is the parent of the directory `git rev-parse --path-format=absolute --git-common-dir`
gives for the tree (the main checkout, for every worktree of it) and `<kind>` is `toolchain` or
`target`, the build the runner is of (tools/conform, "Target areas"), whose probes compile or
not on sources of their own.

The record is `{"format": 1, "probes"}`: `probes` maps the id of a probe to an object that maps
the SHA-256 of a source of it (the bytes `source_sha256` is of) to the roots of the worktrees,
absolute paths, whose builds named that source as not compiling. After every failed build the
runner adds the probes it named with their sources and its root; after the build that succeeds
it adds every probe that build leaves out on an error placed in the probe, those `excluded.json`
kept from an earlier run included, and it takes its root from the sources of the probes that
build compiled and, of those probes, every root that is no longer a directory, whatever its
source. The marks of other worktrees that are
there stay: their trees may differ from this one, and a probe an item makes compile still does
not compile on main. A source with no root and a probe with no source leave the record. It is
read and written under `flock` of `lock` beside it, and written in one step. Probes found by
halving are not in it: they are of the build they were found in.

What the record says decides no verdict. A probe of the build of which `excluded.json` says
nothing (no entry, none to try again) and whose source as it is now the record holds is tried as
a probe an earlier run left out on something that has changed ("What a run does", last case): it
is staged first, and it is left out only when a build of this run names it, so a probe that
compiles in this tree runs, and its verdict is that of a run that finds every probe again. A
probe whose source has changed since the record is not in it and is staged where it lies. The
worktree's `excluded.json` lists none of these probes in `earlier`: the record goes on holding
them. A line on standard error gives their number, and no name.

A record that cannot be read, is not a regular file (a link, a FIFO, a directory), or is not of
this format is said on standard error, ignored, and written again by the next change, as
`excluded.json` is. When the directory cannot be made or is not a directory (a link included),
the lock cannot be opened or is not a regular file, the record cannot be written, or git does not
name the repository of the tree, standard error says so once and the run shares nothing; it is
then a run of the worktree alone, judged the same. A runner given a stand-in for tools/build
shares a record only when it is given one (`shared`), so that the tests share nothing with the
repository.

Measured in a fresh worktree (`tools/conform --filter Foundation/NSURL`, 632 probes):
from nothing, 89 of them were left out in 16 builds and 192 seconds. In `test_shared.py`, 289 of
1,000 probes that do not compile, with a build that names the errors of 25 sources at a time:
from nothing the budget of 40 builds there is used up; with the record of a run of main, 17 builds.

## Builds that are ended

The build runs in a scope of `harness/limited` (PROMPT.md §4.5), whose memory limit the kernel
enforces by killing a process of the scope; systemd then ends what is left of the scope by
SIGTERM. A build that loses a compiler or the build system
this way fails, and what it then prints is of no source: its log ends without a diagnostic, or
with errors that follow from the missing process. Read as a failed build, it would start the
search by halving for a probe that is not there. The runner therefore tells a build that was
ended from one the compiler failed, by the first of these that holds:

- A line of `harness/limited` at the end of the build log (its last 65536 bytes are read; a log
  that is not a regular file or cannot be read shows nothing):
  `harness/limited: the memory limit of <bytes> bytes was reached and the kernel killed <n> of the command's processes (memory.peak <bytes> bytes)`,
  which it prints when the `oom_kill` count of the scope's `memory.events` rose while the command
  ran (`memory.peak cannot be read` in place of the peak when that file cannot be read). It
  decides whatever else the build printed, diagnostics in probes included. The command is the
  process `harness/limited` was started as, so a process beside it writes the line, a moment
  after the command has ended; a line that comes too late for tools/build's answer is not
  seen, and the next two signs are what is left then.
- A line at the end of the build log, read without the colors, in which the compiler's driver
  or clang says that a command of the build was killed from outside:
  `error: <name> command failed due to signal 9` or `signal 15` with whatever follows, or
  `error: unable to execute command: Killed` or `Terminated`, either with or without the name of
  a program and `: ` before it. It decides like the line above. This is how a kill shows where
  `harness/limited` could make no scope or could not watch it, and when the machine itself was
  out of memory. A command that ended by another signal has crashed on what it was given: that
  is an error of the compiler placed in no probe.
- A failed build for which tools/build lists no error and whose log, read in full without
  the colors, holds no `error:` at all, unless the log shows that `harness/limited` did not run
  the build (below). A failure of the linker, or an error of the compiler
  placed in no probe, says `error:` and is searched for as step 5 of "What a run does" says.

A build of tools/build is two steps: the package, with the probes in its stage, and then
every module of `Sources/` for the Nashi target with Nashi's compilers (`tools/build`,
PROMPT.md §6.3). The probes, ProbeKit and the host are of the first step alone and are still
built with the official toolchain ("Not here yet"). When the second step fails, the build has
failed, and tools/build writes one line of its own into the log,
`tools/build: error: <what failed>`,
after whatever the compiler said. The line says `error:`: such a build was not ended, its errors
are of no probe, and the build without a probe of the tree fails the same way, which ends the
run with status 3.

Every line `harness/limited` writes of its own starts with `harness/limited: `. Beside the line
above there is one with which it still runs the command,
`harness/limited: cgroup scope unavailable; falling back to ulimit`; every other says why the
command was not run (a limit or a request it cannot use, a command that is not there). A failed
build without `error:` whose log holds such a line was not ended, because it never ran: the run
ends with status 3 and the line.

A build that was ended is asked for again, at most twice, each time with half the CPUs of the build before
(at least one), and so with half the compile jobs at once. The runner
asks `harness/limited --limits` for the CPUs a build gets (`{"cpus", "memory_max"}`, the second
in bytes) and gives the number for the next build to tools/build as `--cpus <n>`, which gives it
to `swift build` as `--jobs <n>` and to the compilers of the target as their threads. The number holds for the builds of the
rest of the run. The file is there only while a build is waited for, so the host and the probes
run on the CPUs they always have; a file that a killed run left is removed when the next one
starts. Standard error says of each
such build that it was ended and with how many CPUs it is asked for again.

When the build is ended again after the second time, or had one CPU already, or the budget of
builds or seconds is used up, the run ends with status 6 and a message that gives what showed
that the build was ended, how often it was asked for, the CPUs of the last one, its log, and
the memory limit (`NASHI_MEM_MAX`): as the cause when the line of `harness/limited` showed it,
and otherwise as what ends a build this way, with the statement that nothing in the log says
what did. That is a verdict on no probe: nothing is written to the list of probes that
do not compile on account of such a build, no result is written, and nothing is judged.
`tools/conform` exits with the status, and so `make check` fails with it.

## Parts

One Swift module of every probe takes memory with every source in it, in the build system and in
every compiler that reads the module, whatever the number of compile jobs. On the tree of
cycle 25 the build of all as one module reached the 8 GiB of its scope, where the
kernel killed a compiler of 3.5 GiB; with a single compiler, builds of 10913 sources came to
a `memory.peak` of 5.9 and 6.7 GiB. So that the peak of a build does not grow with the tree, one
build holds at most 2048 probes of the tree (the runner's own probes are beside the count),
unless one area alone holds more. A run that is to build more builds them in parts: module by
module, and a module of more than 2048 probes area by area. An area is the smallest part; one
that alone holds more is still one build. A run under a filter that names an area or a probe is
one build. Standard error says into how many parts a run is divided. Built in its 21 parts, the
11361 probes of that tree took 1.3 GiB at most.

The parts are a matter of the tree alone. Nothing of the machine, of its memory, or of the
limits of `harness/limited` enters into them, so the same tree is built in the same parts and
judged the same wherever it is built. A machine whose limit is too small for a part does not
build other parts: its build is ended, and the run ends with status 6 as said above.

Each part is built as the run under its filter builds it ("Filters"), and what that section says
of a build under a filter holds for a part: a probe that compiles only with a declaration in a
file of another part is `build_error`, and two probes of different parts that declare one name
both compile. On a tree of more than 2048 probes that is the verdict of every run of every probe,
`make check` and the gate included; no run builds such a tree as one module. A probe ought to
need no other ("Filters").

For each part in turn the run stages its probes, builds, runs the self-check on that host, and
runs the probes of the part it is to run; the result documents are written when every part is
settled, so a run that stops in any part writes none. Every probe a run of one build would build
and run is built and run, once. The list of probes that do not compile is read and written by
each part as by a run under its filter: an entry found in a part is found `under` its filter,
what a build of every probe found earlier holds for every part, and the entries of the other
parts are kept as "Filters" says.

The parts are built and run at once, and so are the runs of the two builds (tools/conform,
"Target areas"), as the next section says; with `NASHI_CONFORM_SERIAL` set they are built one
after another in the worktree's stages, as before. The times of a full check by step are in
`tools/comparator/README.md` ("The comparator's own tests at once").

## At once

A run through tools/build builds and runs its parts at once. It holds at most three quarters as
many parts as there are CPUs (`SLOTS`), each in a slot of its own, `.build/stages/<n>/` of the
worktree, which the runs of both builds of one `tools/conform` share (`Pool`); of those, at most a
quarter as many as there are CPUs build or type-check at once (`AT_ONCE`: a build may use every
CPU and takes most of the memory), and the others run their hosts, each of which runs its probes
one after another on one CPU (ADR-0372). The parts are taken longest first: those no earlier
run timed, by their number of probes, and then the others by the seconds their builds and launches
took, which a run at once keeps by module or area, with the seconds of the whole run, in
`part-times-<kind>.json` beside the shared record of probes that do not compile ("Shared with other worktrees"). The order decides no result;
a record that is not in its format is ignored and written again. `NASHI_CONFORM_SERIAL` set to
anything but the empty string keeps the serial run, with the worktree's stages and builds of the
worktree, for a comparison and for the tests; a runner given a stand-in for the gateway runs
serially unless it is asked for this (`at_once`). In a run at once:

1. The worktree's stages are emptied, and one build of the worktree is asked for
   (`tools/build --json`, the package and every step for the Nashi target, with only
   `Stage.swift` staged). It counts toward no budget. When it fails, the build fails without a
   probe of the tree and the run ends with status 3, as a serial run ends when the build of its own
   probes alone fails; one that was ended is asked for again as "Builds that are ended" says.
2. Each part takes a slot, under the lock `.build/stages/<n>/lock`, from its staging to its last
   launch: no two runs and no two parts stage into one directory. A slot whose lock another run
   holds for 5 seconds ends the run with status 3, naming the slot.
3. The part is staged in its slot, the package's stage in
   `.build/stages/<n>/package/conformance/ProbeKit/Linux/Stage/` with the worktree's
   `Stage.swift`, the target's in `.build/stages/<n>/target/stage/`, and every build of it is a
   build of that stage alone (`tools/build --slot <n> --stage toolchain|target`, with
   `--cpus` after a build that was ended, half the CPUs the daemon says the build had). The host is
   the one that build makes (`.build/stages/<n>/package/.build/debug/ProbeHost`,
   `.build/stages/<n>/target/probes/bin/ProbeHost`). The daemon shares the limits of
   `harness/limited` among the builds of stages at once: CPUs of their own and as many compiler
   threads each, so that all of them never ask for more than one build of the worktree
   (`tools/build`, "Builds of stages").
4. Everything else of the part is as in a serial run: its builds, its self-check, its launches in
   the plan's order one at a time on the main actor of one host process, and its stage taken away
   when it ends. But two things ("The type-check before a part's first build", "Divided parts"). The signatures of the package are those of the worktree's stage, read once.
5. The list of probes that do not compile is that of the serial run. A serial run's first part
   reads the list as it was, and every later part reads the list as the parts before left it,
   which holds of its probes what the first part's normalization of the list made of them, since
   no part changes an entry of another part's probes. So the first part reads a copy of the list
   as it was, and every other part a copy of the list as a build of none of its probes reads it
   (`normalized`), each below `.build/conform/conformance/holdout/parts/<index>/`; after every
   write of a part, `excluded.json` is written of the entries each part last kept of its own
   probes and of the normalized entries of every other probe, which is the list the serial run
   leaves.
6. The budget of builds and seconds is that of all parts together, taken under one lock, so the
   parts never ask for more builds than a serial run may.
7. When a part stops, every other part is stopped: what they started is killed and nothing more is
   started. The run's stop is that of the first part, in their order, that did not stop for
   another's; no result is written, as when a serial run stops. Of the two builds' runs at once the
   toolchain's stop comes first.

### The type-check before a part's first build

A part that has probes the list keeps out whose status is in question (one to
be tried again, or one to be staged once after a change of another probe) is type-checked before
its first build. The stage is written with all of them. `tools/build --stage <kind> --typecheck-job
--json` gives the command line of a frontend job of the worktree stage, or of a slot stage with
`--slot <n>`. The request builds nothing. The toolchain job uses the debug ProbeStage settings of
`Package.swift` and the worktree modules located through `swift build --show-bin-path`. The target
job uses the target's ProbeKit flags. A run without slots prepares those modules with an empty
stage if no earlier part has built them in this run. The
runner type-checks those probes, and no other, as primary sources among every source of the stage
("The type-check after a failed build"). The probes it names are left out as a failed build would
leave them out, with the same diagnostics, and the list and the shared record keep them; the rest
are built with the others, so the part has one build unless an error is one only a build finds,
which that build names. A type-check that is not conclusive (a frontend that was ended, an error
placed in no probe) leaves the list's entries to the builds as before, and so does a
`tools/build` that gives no job.

### Divided parts

A part whose time by an earlier run, its builds and launches, is more than a third of that run's
length (`LONG_PART`) runs its probes in as many hosts at once as make it no more than a third,
at most `SLOTS` and one a probe. The probes, in id order, are cut into four pieces for each host,
and each host takes a piece at a time and launches it as a part is launched, so every probe runs
once, in a host that has run no more probes before it than in one launch of the part, under the
same limits. No more hosts than `SLOTS` run at once in all the parts together, as before. A run
records part times only for whole parts of unfiltered runs. The phase length is recorded only
when both sets run in full, without a filter, a module selection or requested areas. When both
builds share the pool, both timing records use the length through the last build's run. A part of one build still has one build: the build is not divided.

So every probe's result document, both lists, `STATUS.json`, the probes left out and the number of
builds but for that type-check are those of the serial run of the same tree; `test_at_once.py` holds each run at once of
its trees to the serial one, through changes of probes and of the package, holdout probes, the
search by halving, probes built apart, a filter, modules, a list that cannot be read or is of an
earlier format, a budget used up, and a build that fails outside the probes;
`test_checks_first.py` holds the type-check before a first build and the divided parts. One line on standard error
gives the parts, how many at once, the seconds of the run of the probes, of its builds and of the
build of the worktree, and of the self-checks and launches.

The tests of the judges never build or run the repository's probes: `tools/conform` runs them
with `NASHI_CONFORM_SELFTEST` set, and a runner that was given no stand-in for
`tools/build` then stops with exit code 3 before it touches a file. `make check`
builds and runs the probes once, for the ratchet and the verification of the judges together.

Every build of the package compiles what lies in the stage, so the stage holds probes only while
a run builds and runs them: `tools/build` and `make check` otherwise build
`Stage.swift` alone, and a probe that has stopped compiling is `build_error` in the next run and
fails no other build. Only a run that was killed outright leaves its stage behind, until the
next run.

## Times

A run through tools/build, or at once, prints on standard error a line for each part as it ends
(`parttimes.py`): its build, which is the toolchain's or the target's, its number, module or area
and number of public probes, when it began and ended after the run began, how many builds and
launches it made, the seconds of each and how many processors each kept busy, and the seconds of
the rest, in which a part at once waits for a place to build in. After a part's line, one line a
build (`conform: part-build:`) gives why it was made, how many of its part's public probes were
left out of it and how
long it took: together the table of the builds of a check. A line at the end gives how many processors the parts kept busy over the whole run. The
processor seconds of a build are those tools/build gives (`cpu_seconds` of its answer); those of
a host are sampled while it runs, so a launch shorter than one sample counts none. A line holds
no name of a probe and no count of the holdout's.

## Filters

A probe is one file with one function that needs ProbeKit and the frameworks and no other probe,
so a run under a filter (`tools/conform --filter <Module>[/<Area>[/<name>]]`, plain, with or
without `--holdout`) hands the build the probes under the filter, of the sets it runs, with the
runner's own probes, and nothing else of the tree: it waits for no other area, and a probe
outside the filter that does not compile costs it no build. Everything else of "What a run does"
is as it is; the table, the token, and the host are of that stage.

The gate (`--gate --holdout --filter <Module>/<Area>`) is no such run. Its filter names the area
it judges, and it exits 0 only if the ratchet holds, which is over
every listed probe: it builds and runs every probe, whoever asks for it, from the run the ratchet
of `make check` made in the same session or from a run of its own ("Sessions"); with `--modules`
it is as "Modules" says.

What a run under a filter does not show of the probes outside it, the runs of every probe do:
`tools/conform --ratchet` (`make check`), `--verify-judges`, a run without a filter, and the gate
and the record of the merge queue build every probe, so a probe outside the filter that stopped
compiling, or that compiles and records something else, is reported there. On a tree of at most
2048 probes they stage every probe in one build, as before; on a larger one they build every
probe part by part, and what one module of all would show between probes of different parts no
run shows ("Parts").

The probes are still compiled as one Swift module, and the build under a filter is a smaller one:

- A probe that compiles only with a declaration in the file of a probe outside the filter is
  `build_error` under the filter and compiles in a build that holds both. The runs of every
  probe decide; a probe ought to need no other.
- A probe that compiles alone and not beside a probe outside the filter (two declarations of one
  name) compiles under the filter and is `build_error` in a build that holds both; the runs of
  every probe are the ones the ratchet and the merge queue judge.

The list of probes that do not compile serves both kinds of build, and a finding never decides
for a build wider than the one it was made in:

- What the build of every probe found, in a probe's own source or row, holds for every build
  under a filter while the probe's source and what it reaches of the package are as they were:
  the probe is not staged, or after a change of other probes is staged once, as "What a run
  does" says.
- What a build under a filter found holds for that filter and the narrower ones. A run of every
  probe, or under a wider filter, stages the probe as if the list did not name it, and keeps the
  entry for the runs under the filter unless its own build finds the probe too.
- What a run does not build it keeps as the list has it while the probe's source and what it
  reaches of the package are as they were, so a run under a filter takes nothing from what the
  full run found elsewhere, a probe found by halving included while nothing in the tree has
  changed. When a probe has changed, the entries kept are marked (`carried`), and the run that builds such a probe next
  stages it once in its first build, as after any change of other probes: the run under the
  filter has not shown that the probe still fails beside the probes as they are now.

A run under a filter is never the run a session judges again ("Sessions").

## Modules

`tools/conform --modules <Module>,...` (with `--ratchet`, `--gate`, or a plain run) is the run for
a change that reaches probes and no judge; `tools/check-scope` decides which modules they are
from the paths of the change, for `make check` and the merge queue. A module is the first
component of a probe's id.

With `--ratchet` the modules narrow nothing of the run: a probe of any module may import any
framework, so which probes a change of a source reaches cannot be told from the paths. Every
probe of both sets is built and run, every listed probe must still pass, and the verification of
the judges (`conformance/verification/README.md`) is made on the results of that run and decides
as in a full run. Only the comparator's own tests and these tests are not run: a change that
reaches a judge is given no `--modules` by `tools/check-scope`.

With `--gate` and in a plain run (the record of the merge queue), which follow the ratchet of
`make check` on the same tree, the run differs from the one above in this:

- Step 4 and 5 are as they are: every probe is staged and built. All probes are compiled as one
  Swift module, so a declaration in one module's probe, or an extension its framework adds, can
  stop a probe of any other module from compiling, and only a build of all of them shows it.
- Step 7 runs the probes of the modules named, of the sets the mode runs.
- Step 8 writes their documents and, for every probe of another module that the build left out
  because it does not compile, its `build_error` document too, in place of what an earlier run
  left for it. The results of the other probes of other modules are left as they are and are
  not judged: they are of whatever tree was run last.
- `tools/conform` then has the comparator check the gate's ratchet for the listed probes of the
  modules named and for the listed probes among those left out, so a probe of any module that
  passed and no longer compiles closes the gate, as in a full run. A plain run judges and records
  each module named as with `--filter <Module>`, and the lines of the other modules in the lists
  of passing probes stay.

What such a gate or record does not show is a probe of another module that still compiles and
records something else; the ratchet of `make check`, which the merge queue runs first on the
same tree and in the same session, runs every probe and shows it.

## Sessions

The merge queue judges one tree three times in one attempt: the ratchet of `make check`, the
gate, and the record. It sets `NASHI_CONFORM_SESSION` to a value of its own (16 to 64 lowercase
hexadecimal digits) for the three, and a run in a session that finds the record of an earlier run
of the same session judges the results of that run and builds and runs nothing, when all of
this holds:

- the tree is the same: the package (`Package.swift`, `Sources/`, `ThirdParty/`, `toolchain/`,
  ProbeKit, the host, by path, size, and modification time, which is what the build goes by),
  every probe of both sets and the runner's own (by their bytes), `runner.py`, the sets built,
  `--timeout`, the pinned time zone, and the class names of `api-docs/`;
- the earlier run ran every probe this one is to run: it was a run of every probe, or of modules
  that include the modules of this one; a run under `--filter` is never taken;
- the result of every probe this run is to run is still where the earlier run wrote it.

It says so on standard error, naming the record, `.build/conform/conformance/holdout/session.json`
(`{"format": 2, "session", "key", "prefix", "modules", "left_out"}`; a record of format 1 was made
by a host whose hash seed nothing pinned and is never taken). Every run that builds
removes the record first and writes it again only when it has written its results, so a run that
stopped leaves none; a run outside any session removes it and writes none. A record that cannot
be read is ignored and said so. `tools/conform --selftest` runs its tests outside the caller's
session.

## Results

| `status` of the document | When | `detail` |
|---|---|---|
| none | the probe ran to its end: the bytes the host wrote, unchanged | |
| `trap` | the host died in the probe, at the head of a launch, after `nashiUnimplemented` printed its report; `trap` is the API it names | what the host and the probe printed from the probe's start on |
| `crash` | the host ended in the probe, at the head of a launch, in any other way, an exit with any status included | how it ended, and the same |
| `timeout` | the probe ran longer than `--timeout` (default 10 seconds, at most 600; "The time of a probe") | which limit was passed, and the counted and the waiting time |
| `build_error` | the probe does not compile | the compiler's diagnostics |

Every document other than the host's own is `{"detail", "probe", "schema", "source_sha256",
"status"}`, with `"trap"` for a trap, and a `detail` of at most 4,000 characters, cut at the front
and then begun with `[...]`.

## What is written, and where

Everything that can name or quote a holdout probe is written below
`.build/conform/conformance/holdout/`, a path the hooks close to implementers (PROMPT.md §7.4), and
nowhere else. Standard error names a holdout probe only as "a holdout probe of `<Module>/<Area>`".

| Path | Content |
|---|---|
| `.build/conform/conformance/holdout/results/` | the results of both sets, laid out as the comparator reads a results directory (`<id>.json`, holdout `_holdout/<id>.json`); this is the directory judged |
| `.build/conform/results/<id>.json` | the same documents of the public probes, for people to read |
| `.build/conform/conformance/holdout/build-failure-*.txt` | protected build diagnostics, retained for the results and the exclusions that refer to them |
| `.build/conform/conformance/holdout/launch/<n>/` | plan, output, and log of every launch of the last run |
| `.build/conform/conformance/holdout/tree/` | the copy of the staged probes `tools/gen-registry` reads |
| `.build/conform/conformance/holdout/excluded.json`, `table.json`, `gen-registry.txt` | the probes that do not build, of both sets; the table of the whole tree; what `tools/gen-registry` said when it refused |
| `.build/conform/conformance/holdout/session.json` | the record of the session's run ("Sessions"); it names the probes left out, of both sets |
| `.build/conform/self-check/<n>/` | the launches of the self-check, which hold nothing of a probe of the tree |
| `.build/conform/conformance/holdout/parts/<index>/` | in a run at once: what the runner of each part keeps of its own, its copy of the list of probes that do not build and its copy of the staged probes for `tools/gen-registry` ("At once") |
| `.build/stages/<n>/` | in a run at once: the slots, each with its lock, the package of its stage and the target's stage, and what their builds made; a holdout probe is staged below its `conformance/holdout/`, as in the worktree's stage |
| `Stage/probes/<function>.swift` | during a run: a staged public probe; the compiler takes no two files of one name, so the file is named after the function |
| `Stage/again/<function>.swift` | during a run: a public probe that an earlier run left out, staged first ("What a run does") |
| `Stage/conformance/holdout/` | during a run: the staged holdout probes, under names that say nothing (`held_<hash>.swift`, staged first `again_<hash>.swift`), the table, and `Staged.swift` |

The runner writes only through real directories. A symbolic link, a FIFO, or a file where a
result goes is replaced by the result and never written through; a directory there, anything but
a directory on the way to it, and an entry that differs from a name on its path only in letter
case end the run with status 3, named. A stage directory that is not a real directory does too.

## Exit statuses of `tools/conform` that come from the run

| Status | Meaning |
|---|---|
| 2 | the tree cannot be used: `oracle/ORACLE_ENV.json` or `api-docs/` is unusable, `tools/gen-registry` refuses the probe tree, a probe of the tree uses the module name `ProbeKitSelfTest`, `--timeout` is not a number in 0.001...600, a module of `--modules` is no name, `NASHI_CONFORM_SESSION` names no session |
| 3 | the run failed, which is a verdict on no probe: tools/build did not answer or answered something else than it documents, the build fails without any probe of the tree, the host is not there or is of another stage, the self-check failed, the host cannot run in the pinned time zone, its journal does not fit the plan, a document is not the probe's, something is in the way of a file, `harness/limited --limits` gave no limits, `harness/limited` did not run the build, the run was ended by SIGTERM, a slot of a run at once is held by another run ("At once") |
| 6 | a build was ended by a signal or by the memory limit of its scope, or failed without naming any error, and did so again each time it was asked for with fewer CPUs ("Builds that are ended"), which is a verdict on no probe |

Nothing is judged after any of them, and when `tools/gen-registry` refuses the tree the comparator is
asked only what is wrong with the tree and writes nothing. A probe never causes them: what a
probe does wrong is a `status`.

## Self-check

No oracle judges the runner, so every run first gives the real host a plan of another stage,
which it must refuse with status 64 and without output, and then runs the seven probes of
`SelfProbes/` in it and requires of each exactly the outcome it was written for: `ok` (its three records, an
integer array, a floating-point number, a string), `environment` (the locale and time zone the
host journaled, and `SWIFT_DETERMINISTIC_HASHING` as the host sees it: `1`, or unset in the runs
of `tools/conform --retract-chance-passes` that must have a random seed), `modules` (it imports the framework modules a probe may import, each a target of `Package.swift`
and a dependency of `ProbeStage`, and records their names: `Combine`), `run_loop` (a block put on the main queue and one put on the run loop both run
while the probe drives the run loop, on the main thread), `trap` (status `trap`, naming its API),
`crash` (status `crash`, with its message and with the line it printed on standard output
before), and `timeout` (status `timeout`, launched alone with 0.3 seconds). `crash` and `trap`
each lead a launch. The others may run 900 seconds each (`HANG_LIMIT` of `harness/hang_limit.py`: their limit only
stops a hang), whatever `--timeout` says, and in these
launches a host that ends anywhere but in the first probe has a journal that does not fit.
Anything else ends the run with status 3. `make check` reaches this through
`tools/conform --ratchet`.

## Plan

`ProbeHost <plan file> <output directory>`. The plan is text, one statement to a line, each line
ended by a newline:

```
plan 2
stage <token>
timeout_ms <whole milliseconds, 1...900000>
timezone <identifier>
class <name>                       zero or more
probe <id> <source_sha256>         one or more, in the order to run
```

`stage`, `timeout_ms`, and `timezone` are stated once, in any order after the first line. The
token is 64 lowercase hexadecimal digits that `runner.py` computes from the table and the hashes
of the staged sources and writes into the stage; a host built from another stage refuses the
plan, so a host that the build did not renew is never run. The host refuses a plan of another
format, with a line that does not fit, without one of the three, with no probe, with a probe or
a class twice, or with a value that is not of its form.

## Environment

The host is launched with `TZ` set to the pinned time zone, `LANG` and `LC_ALL` set to `C`, every
other `LC_` variable and `LANGUAGE` removed, `SWIFT_BACKTRACE=enable=no`,
`SWIFT_DETERMINISTIC_HASHING=1` whatever the caller set (Swift's hash seed is otherwise random in
every process, and the toolchain's Foundation answers some lookups by it; ADR-0056), an empty directory as
its working directory, no standard input, a core limit of one byte (the kernel then hands a
crash to no core handler, and a probe that crashes ends the host at once), in a session of its
own, which is killed when the host has ended, and through `harness/limited` (PROMPT.md §4.5). It
makes its standard output unbuffered, so that what a probe prints is in the log before the next
line of the journal, and refuses to run when it cannot. It
makes the plan's time zone the `TZ` of its own process, which Foundation reads when it is first
asked for the current time zone, and runs nothing when its current time zone is then
another one. No public API sets the default locale, and the Foundation of the stock toolchain
has a fixed one, so the locale is journaled and not required: a probe that depends on the
default locale (PROMPT.md §7.1 forbids it) fails by comparison with its golden.

## Journal

`<output directory>/journal.txt`, created by the host, one event to a line; each line is also
printed on standard error after `ProbeHost: `.

| Line | When |
|---|---|
| `begin <token>` | first |
| `env <locale> <timezone>` | second: the identifiers of the current locale and time zone |
| `stop environment` | after `env` when the time zone is not the plan's; the host then exits with status 65. Only this line says so: status 65 without it is not the host's |
| `start <id>` | before a probe runs |
| `time <id> <counted> <waiting>` | before the `done` of a probe that ran, with its [times](#the-time-of-a-probe) in whole milliseconds; a probe without it has no time |
| `done <id>` | after the probe's document is written |
| `timeout <id> <counted> <waiting>` | when the probe passed `timeout_ms` or the wall-clock bound ("The time of a probe"), with both times in whole milliseconds; the host then exits with status 70. The counted time is at least `timeout_ms` exactly when that limit was passed |
| `missing <id>` | in place of `start` and `done`, when the table has no such probe |
| `end` | after the last probe; the host then exits with status 0 |

Probes run in the plan's order, one at a time, on the main actor, each started from the main run
loop, which the host turns without waiting between probes (`ProbeStart` of ProbeKit; a host built
without ProbeKit's run-loop set calls each probe directly, "The Nashi target"). A journal whose last line is a
`start` is that of a host that ended in that probe, and one whose last line is a `done` that of
a host that ended between two probes ("What a run does", step 7).

## The time of a probe

The limit of a probe, `timeout_ms` (10 seconds unless `--timeout` says otherwise), is of its
counted time: the wall-clock time since it began, less the time the host's main thread, which runs
it, stood runnable without a processor since then (the second field of `/proc/self/schedstat`).
So a probe on a loaded machine has the time it has on an idle one. Time the thread sleeps or is
blocked counts, so a hang and a probe that waits too long end as on an idle machine, and so does
the time its other threads wait for a processor meanwhile. The kernel adds a wait to its figure
when the wait ends: past the limit, a thread that is runnable and has not run since the watchdog
last looked (10 ms before) is judged at a later look. Where the kernel gives no figure (the file
cannot be read, or states no time run), the wall clock alone counts.

Whatever it waited for, a probe ends at 600 seconds of wall-clock time, the longest limit a plan
`--timeout` may state (`HostWatchdog.wallBoundSeconds`, `runner.WALL_BOUND`); a plan with a longer
limit, the self-check's, has that limit as its bound. The timeout's message states
which of the two was passed, the counted time, and the waiting time. A host that gets no processor
for its watchdog either is ended by `runner.py`, when nothing was added to its journal for that
bound and 90 seconds more; the probe it was in is a `timeout`, without the two times, which only
the host knows. `runner.py` ends no host for its time before that, however many probes its plan
holds.

## Output

`<output directory>/<n>.json`: `Recorder.resultJSON(sourceSHA256:)` with the plan's hash, for
the probe at position `<n>` of the plan, counted from 0, when it is journaled as `done`.

## Exit statuses of the host

| Status | Meaning |
|---|---|
| 0 | `end` was journaled |
| 64 | the command line, the plan, or the output directory cannot be used, the host is of another stage or of none, or standard output cannot be made unbuffered; nothing was run |
| 65 | the time zone is not the plan's; nothing was run |
| 70 | a probe ran past its time |
| 71 | the main run loop does not run a block the host put on it |

## The Nashi target

Every build of tools/build has a third step (the docstring of `target.py`): with
`.build/nashi-target/flags.json` of the second step it compiles, for `<arch>-nashi-linux-gnu` and
against Nashi's `Foundation` as it is, the core of ProbeKit (`../README.md`, "Source sets"), a stage
that holds the self-probes of `SelfProbes/` and their table, and `Host/main.swift`, into
`.build/nashi-target/ProbeKit/`, and then runs that host as "Self-check" says: a plan of another
stage must be refused, and `ok`, `environment`, `modules`, `trap`, `crash` and `timeout` must each
end as written. ProbeKit's run-loop set is built too, so the host starts each probe from the main
run loop as on Linux. The self-probe `run_loop` also puts a block on the main queue and needs
`DispatchQueue`, `Thread` and `NSLock`, which the target lacks (the set `main-queue` of
`target.py`, which holds no file), and is not staged. A step
that fails fails the build (`probekit_ok` of the daemon's answer), and what the compiler said is in
the build log. `.build/nashi-target/ProbeKit/flags.json` is the flags of the second step with the
search paths of that ProbeKit added: what a stage of probes for the target will be compiled with.

The host is written for both builds: it writes, locks, waits and reads the time with the C
library, since the target has none of `FileHandle`, `NSLock`, `Thread`, `DispatchTime` and
`NSTimeZone` yet.

## The clock of a probe

The host built for the Nashi target is launched with `NASHI_CLOCK=loops`: the time a probe lets pass is the virtual
clock's and not the machine's (docs/spec/NashiHost/VirtualClock.md, "In the probe host"), so a result does not depend
on how busy the machine is. The areas `MACHINE_CLOCK` of `runner.py` names keep the machine's clock, each with what its
probes measure: real threads, sockets, processes or a sound device. The list is of whole areas. A launch has one clock,
so it ends where the next probe has the other. Hosts of the toolchain's build never have the variable. The limit of a
probe's time counts the machine's time either way.

## Not here yet

- No probe of `conformance/` is built or judged for the Nashi target (PROMPT.md §6.3):
  every result of a run is one of tools/build's first step, and
  the third step runs the self-probes only. The areas of `conformance/TARGET_AREAS.txt` are
  `M4/probe-stage-on-target`.
- ProbeKit's objects set (`../README.md`, "Source sets") is not built for the target: it waits
  for the types it converts, and the self-probe `run_loop` for `Dispatch`, `Thread` and `NSLock`. `target.py` names
  each in the build log; moving a set into `TARGET_SETS` there is all that building it takes.
- Screenshots (`r.screenshot`, PROMPT.md §7.8) exist only where UIKit does; the host writes none.
- The self-check is the only test of `Host/main.swift`; its refusals of a malformed plan other
  than a plan of another stage have no test, because `runner.py` writes no such plan.
- `tools/comparator/README.md` still names `.build/conform/results` as the directory judged and
  says the runner is not there; with the runner, that directory holds the public results only.
- A run that runs holdout probes hands their sources to tools/build, which builds the whole
  package in `.build/` (in a run at once the stages in `.build/stages/<n>/`) and keeps the
  compiler's output in `.harness/build/`, both outside the sealed directory; the run at once
  changes neither what lies there nor what the sealed directory keeps. The staged name of a holdout probe says nothing, but the objects and the
  host name the probe, and a diagnostic about it quotes its source in the daemon's log and in
  its answer to every request of the same batch. The runner cannot close that: it needs a build
  whose products and log lie below a sealed path, which is a change of `tools/build`
  and `tools/build`, or of the hooks. A run without the holdout builds none of it.
- The hooks close a path that contains `conformance/holdout/`; a recursive search started at
  `conformance/ProbeKit` or at `.build` still descends into the sealed directories.
