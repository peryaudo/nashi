<!-- SPDX-License-Identifier: Apache-2.0 -->
# The Linux probe runner

The Linux side of a probe (PROMPT.md §7.1): the same sources the oracle builds for the simulator
are built here against Nashi and run, and each probe gets the result document the comparator
judges against its golden. `tools/conform` starts the runner; nothing else does.

This file is the one statement of what the runner shares with anything else (RULEBOOK R51): what
`tools/conform` may expect of a run, and the protocol between `runner.py` and the host. What it
does not state is cited: the result document and where a result lies are the contract of
`tools/comparator/README.md` ("Documents", "Where things are"), `schema` 1; the table of probes is
the one in the docstring of `tools/gen-registry`, format 2; the build is asked of
`harness/build-request --json`, whose answer and exit statuses that tool documents.

| Convention | Sections | Version |
|---|---|---|
| Host protocol | "Plan", "Journal", "Output", "Exit statuses of the host" | `plan` 1 |

## Files

| File | What it is |
|---|---|
| `runner.py` | the run: stage, build, self-check, launches, result documents |
| `Host/main.swift` | the host, the target `ProbeHost` of `Package.swift` |
| `Stage/` | the stage, the target `ProbeStage`: the module the probes are compiled in, apart from the host, so that no declaration of a probe meets one of the host. Git keeps `Stage.swift`, which lets the package build without a stage; everything else there is the copies of one run, written and taken away by `runner.py` |
| `SelfProbes/` | the runner's own probes, module `ProbeKitSelfTest`, staged with every build |
| `test_runner.py` | tests of `runner.py` and of its use by `tools/conform`, against stand-ins for the gateway and the host; run by `tools/conform --selftest`, and so by `make check` |

## When it runs

`tools/conform` runs the probes before it judges, in every mode, unless `--root` or `--results`
says that the results come from somewhere else. A plain run runs the public probes under the
filter, and the holdout's too with `--holdout`; `--ratchet` and `--gate` run every probe of both
sets. The comparator then judges the directory the run wrote, in place of `.build/conform/results`.

## What a run does

1. Takes the lock `.build/conform/runner.lock`, which `tools/conform` holds until it has judged.
2. Reads the time zone of `oracle/ORACLE_ENV.json`, the class names of `api-docs/*.json` (symbols
   of kind `class`; without an `api-docs` or a `<Module>.json` there is none, and ProbeKit stops
   every probe that takes a snapshot), and the table of the whole tree from `tools/gen-registry`.
3. Removes the results of the probes it is about to run, so that no result outlives the run that
   was to replace it.
4. Stages every public probe of the tree, whatever the filter, with the runner's own probes, and
   the holdout probes only when the run is to run them: copies each source into `Stage/` and has
   `tools/gen-registry` write the table of exactly those copies. The bytes copied are the bytes
   hashed for `source_sha256`. Whatever else lies in the stage is removed.
5. Asks the build daemon for a build. When it fails, every probe with an error diagnostic in its
   staged source or in its row of the table is `build_error` with those diagnostics, and the build
   is asked for again without them, within the budget of builds stated below. When the compiler places the errors in no
   probe (a declaration of a probe that meets one outside its file, an error of the linker), the
   build is asked for with the runner's own probes alone: if that fails too, the failure is not
   the probes' and ends the run; otherwise the probe that causes it is searched for by halving
   (the last probe, in id order, of the shortest run of probes with which the build fails) and
   is `build_error`. The diagnostics are those the build daemon lists; when it lists no error
   for a failed build, they are read from the log it names, without the colors the compiler
   gives them where the terminal type allows, which the daemon's list does not see through.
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

A probe known not to compile is not staged again while nothing it was compiled from or against
has changed: `excluded.json` keeps the diagnostics together with a signature of the package's
sources (`Package.swift`, `Sources/`, `ThirdParty/`, `toolchain/`, ProbeKit, the host; by path,
size, and modification time, which is what the build goes by) and of every probe source of the
build. A list that cannot be read is ignored, said so, and written again.

The compiler stops at the first sources it cannot compile, so one failed build names some of the
probes that do not compile and not all of them, and how many it names depends on how its jobs
were scheduled. The runner therefore builds again for as long as a failed build leaves out a
probe that was staged, and writes `excluded.json` after every failed build, so a run that is
stopped keeps what it found. After every failed build it prints one line on standard error with
the number of builds asked for and the number of probes left out so far, and no name.

After any change the probes an earlier run left out are tried again, every one, and none of
them is `build_error` in a run before a build of that run has named it; what the list says of
them decides only where they are staged, so it can hide no probe that compiles again, whatever
has changed (its source, ProbeKit, the package, another probe whose declaration it met or
used). The first build stages them where every probe lies. When it fails and names probes, the
earlier ones it did not name are staged first from then on, once in a run (`Stage/again/`, and
`again_` in place of `held_` for a holdout probe): the compiler takes the sources in the order
of their paths, 25 to a job, and a failed build names the errors of the jobs that ran, so it
names the earlier ones about 50 at a time, wherever they lie in the tree, where it otherwise
names a few of them in each of many builds (on the 6,018 public probes of cycle 14: 181 that do
not compile, 25 failed builds from nothing, 6 with the list of an earlier run). One that no
build names is in the build that succeeds, and runs. A second line on standard error gives the
number of probes staged first, and no name. A build that fails without an error placed in a
probe (the search by halving) moves none.

`excluded.json` is `{"cache": 1, "signature", "probes", "earlier"}`: `probes` maps the id of each
probe found not to compile on the sources of `signature` to its diagnostics, and `earlier` lists
the ids an earlier run found on other sources and no build has settled since: the probes of a
run that was stopped before it got to them, and the holdout probes while runs without the
holdout build none of them. A list without `earlier` has none. A probe that has left the tree
leaves the list.

One run asks for at most 200 builds, counting those of the search by halving, and for none once
3600 seconds have passed since it asked for the first; a build already asked for is waited for.
A run that needs more ends with status 3 and a message that gives the builds asked for, the
seconds, the number of probes left out so far, and both limits. The next run goes on from the
probes the stopped one kept: as they are while no source has changed, and otherwise by trying
them again as said above. The budget bounds what a cause
shared by many probes costs (a ProbeKit name every probe calls, say, would otherwise take one
build for every few probes, with `runner.lock` and the merge queue held); it is not a limit on
how many probes may fail to compile.

The tests of the judges never build or run the repository's probes: `tools/conform` runs them
with `NASHI_CONFORM_SELFTEST` set, and a runner that was given no stand-in for
`harness/build-request` then stops with exit code 3 before it touches a file. `make check`
builds and runs the probes once, for the ratchet and the verification of the judges together.

Every build of the package compiles what lies in the stage, so the stage holds probes only while
a run builds and runs them: `harness/build-request` and `make check` otherwise build
`Stage.swift` alone, and a probe that has stopped compiling is `build_error` in the next run and
fails no other build. Only a run that was killed outright leaves its stage behind, until the
next run.

## Results

| `status` of the document | When | `detail` |
|---|---|---|
| none | the probe ran to its end: the bytes the host wrote, unchanged | |
| `trap` | the host died in the probe, at the head of a launch, after `nashiUnimplemented` printed its report; `trap` is the API it names | what the host and the probe printed from the probe's start on |
| `crash` | the host ended in the probe, at the head of a launch, in any other way, an exit with any status included | how it ended, and the same |
| `timeout` | the probe ran longer than `--timeout` (default 10 seconds, at most 600) | |
| `build_error` | the probe does not compile | the compiler's diagnostics |

Every document other than the host's own is `{"detail", "probe", "schema", "source_sha256",
"status"}`, with `"trap"` for a trap, and a `detail` of at most 4,000 characters, cut at the front
and then begun with `[...]`.

## What is written, and where

Everything that can name or quote a holdout probe is written below
`.build/conform/conformance/holdout/`, a path the hooks close to implementers (RULEBOOK R56), and
nowhere else. Standard error names a holdout probe only as "a holdout probe of `<Module>/<Area>`".

| Path | Content |
|---|---|
| `.build/conform/conformance/holdout/results/` | the results of both sets, laid out as the comparator reads a results directory (`<id>.json`, holdout `_holdout/<id>.json`); this is the directory judged |
| `.build/conform/results/<id>.json` | the same documents of the public probes, for people to read |
| `.build/conform/conformance/holdout/launch/<n>/` | plan, output, and log of every launch of the last run |
| `.build/conform/conformance/holdout/tree/` | the copy of the staged probes `tools/gen-registry` reads |
| `.build/conform/conformance/holdout/excluded.json`, `table.json`, `gen-registry.txt` | the probes that do not build, of both sets; the table of the whole tree; what `tools/gen-registry` said when it refused |
| `.build/conform/self-check/<n>/` | the launches of the self-check, which hold nothing of a probe of the tree |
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
| 2 | the tree cannot be used: `oracle/ORACLE_ENV.json` or `api-docs/` is unusable, `tools/gen-registry` refuses the probe tree, a probe of the tree uses the module name `ProbeKitSelfTest`, `--timeout` is not a number in 0.001...600 |
| 3 | the run failed, which is a verdict on no probe: the build daemon did not answer or answered something else than it documents, the build fails without any probe of the tree, the host is not there or is of another stage, the self-check failed, the host cannot run in the pinned time zone, its journal does not fit the plan, a document is not the probe's, something is in the way of a file, the run was ended by SIGTERM |

Nothing is judged after either, and when `tools/gen-registry` refuses the tree the comparator is
asked only what is wrong with the tree and writes nothing. A probe never causes them: what a
probe does wrong is a `status`.

## Self-check

No oracle judges the runner, so every run first gives the real host a plan of another stage,
which it must refuse with status 64 and without output, and then runs the six probes of
`SelfProbes/` in it and requires of each exactly the outcome it was written for: `ok` (its three records, an
integer array, a floating-point number, a string), `environment` (the locale and time zone the
host journaled), `run_loop` (a block put on the main queue and one put on the run loop both run
while the probe drives the run loop, on the main thread), `trap` (status `trap`, naming its API),
`crash` (status `crash`, with its message and with the line it printed on standard output
before), and `timeout` (status `timeout`, launched alone with 0.3 seconds). `crash` and `trap`
each lead a launch. The others may run 10 seconds each, whatever `--timeout` says, and in these
launches a host that ends anywhere but in the first probe has a journal that does not fit.
Anything else ends the run with status 3. `make check` reaches this through
`tools/conform --ratchet`.

## Plan

`ProbeHost <plan file> <output directory>`. The plan is text, one statement to a line, each line
ended by a newline:

```
plan 1
stage <token>
timeout_ms <whole milliseconds, 1...600000>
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
other `LC_` variable and `LANGUAGE` removed, `SWIFT_BACKTRACE=enable=no`, an empty directory as
its working directory, no standard input, a core limit of one byte (the kernel then hands a
crash to no core handler, and a probe that crashes ends the host at once), in a session of its
own, which is killed when the host has ended, and through `harness/limited` (PROMPT.md §4.5). It
makes its standard output unbuffered, so that what a probe prints is in the log before the next
line of the journal, and refuses to run when it cannot. It
makes the plan's time zone its default and runs nothing when its current time zone is then
another one. No public API sets the default locale, and the Foundation of the stock toolchain
has a fixed one, so the locale is journaled and not required: a probe that depends on the
default locale (RULEBOOK R20 forbids it) fails by comparison with its golden.

## Journal

`<output directory>/journal.txt`, created by the host, one event to a line; each line is also
printed on standard error after `ProbeHost: `.

| Line | When |
|---|---|
| `begin <token>` | first |
| `env <locale> <timezone>` | second: the identifiers of the current locale and time zone |
| `stop environment` | after `env` when the time zone is not the plan's; the host then exits with status 65. Only this line says so: status 65 without it is not the host's |
| `start <id>` | before a probe runs |
| `done <id>` | after the probe's document is written |
| `timeout <id>` | when the probe ran longer than `timeout_ms`; the host then exits with status 70 |
| `missing <id>` | in place of `start` and `done`, when the table has no such probe |
| `end` | after the last probe; the host then exits with status 0 |

Probes run in the plan's order, one at a time, on the main actor, each started from the main run
loop, which the host turns without waiting between probes. A journal whose last line is a
`start` is that of a host that ended in that probe, and one whose last line is a `done` that of
a host that ended between two probes ("What a run does", step 7). `runner.py` also ends a host that has not
ended after the time its probes may take and 30 seconds more; the probe it was in is a `timeout`.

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

## Not here yet

- Screenshots (`r.screenshot`, PROMPT.md §7.8) exist only where UIKit does; the host writes none.
- The self-check is the only test of `Host/main.swift`; its refusals of a malformed plan other
  than a plan of another stage have no test, because `runner.py` writes no such plan.
- `tools/comparator/README.md` still names `.build/conform/results` as the directory judged and
  says the runner is not there; with the runner, that directory holds the public results only.
- A run that runs holdout probes hands their sources to the build daemon, which builds the whole
  package in `.build/` and keeps the compiler's output in `.harness/build/`, both outside the
  sealed directory. The staged name of a holdout probe says nothing, but the objects and the
  host name the probe, and a diagnostic about it quotes its source in the daemon's log and in
  its answer to every request of the same batch. The runner cannot close that: it needs a build
  whose products and log lie below a sealed path, which is a change of `harness/build-daemon`
  and `harness/build-request`, or of the hooks. A run without the holdout builds none of it.
- The hooks close a path that contains `conformance/holdout/`; a recursive search started at
  `conformance/ProbeKit` or at `.build` still descends into the sealed directories.
