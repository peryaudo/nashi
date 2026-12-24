<!-- SPDX-License-Identifier: Apache-2.0 -->
# OracleHost and the oracle run

`oracle/run.sh` is the Mac side of the oracle (PROMPT.md §7.2). It builds `OracleHost.app`, a test
app of our own that holds ProbeKit, the registration table, and the probes asked for, runs it in
the iOS simulator, and turns what the probes recorded into goldens. Only the oracle daemon starts
it (PROMPT.md §4.5).

This file is the one statement of what the run shares with anything else
(`.claude/agents/nashi-implementer.md` R51): the
command line, exit statuses, and report, for the oracle daemon; the plan, journal, and output, for
the host app and `run.py`. Each has a number that rises with every incompatible change, in the same
unit of work as the code. The result document, the place of a golden, and the line format of
`quarantine.txt` are not stated here: their contract is `tools/comparator/README.md` ("Documents",
"Where things are"), and the table of probes is the one in the docstring of `tools/gen-registry`.

| Convention | Sections | Version |
|---|---|---|
| Command and report | "Command line", "Exit statuses", "Report", "What is written" | `report` 1 |
| Host protocol | "Plan", "Journal", "Output" | `plan` 1 |

## Files

| File | What it is |
|---|---|
| `oracle/run.sh` | finds the `python3` that comes with Xcode and starts `run.py` |
| `run.py` | the run: environment check, build, device, three runs, goldens, quarantine |
| `app_tree.py`, `Sources/AppTree/` | app-tree runner and linked capture helper, invoked through `run.py --app-tree` (contract in `oracle/README.md`, "App tree") |
| `Sources/Core/` | the host without UIKit: plan, journal, watchdog, running a probe; the target `OracleHostCore` of `Package.swift`, tested on Linux by `Tests/` |
| `Sources/App/` | the UIKit entry point and snapshot self-test, compiled only for the simulator |
| `Tests/` | XCTest cases for `Sources/Core` (`HostPlanTests`, `HostRunTests`), run by `make test` |
| `pytests/` | tests of `oracle/run.sh` against stand-ins for Xcode's tools (`test_run.py`), of the daemon's run job (`test_daemon.py`, contract in `oracle/README.md`), and of `--input` and the daemon's fuzz batches (`test_fuzz.py`, which `test_daemon.py` loads with its own), all run by `make lint` through `test_run.py` |

The snapshot self-test runs before `HostRun` is created, so a completed, uncached probe result
from the item branch establishes that the simulator built and passed the self-test. The oracle
cache keys an answer by the probe source and environment, so a cached golden can be reproduced
without building a changed OracleHost. For the snapshot implementation, use the public
`UIKit/Snapshot` baseline probe that records a view with two nested subviews through `r.snapshot`.
Its golden must come from an oracle run of the item branch with a result whose `cached` member
is `false` and whose status is `golden` (see the Cache and Result sections of `oracle/README.md`).
The Linux build and the stand-in tests cannot establish this simulator result.

## Command line

```
oracle/run.sh [--root <dir>] [--out <dir>] [--work <dir>] [--timeout <seconds>]
              [--ids-file <file>] [--input <file>] [<probe-id>...]
```

- `--root`: the tree to read: `oracle/ORACLE_ENV.json`, `tools/gen-registry`, `api-docs/`,
  `conformance/ProbeKit/Sources`, the probe trees, the test fonts. Default: the tree `run.sh` is in.
- `--out`: the tree to write goldens and quarantine lines into. Default: the root.
- `--work`: build products, logs, screenshots, and `report.json`. Default: `<root>/oracle/cache/run`.
  What an earlier run left there is removed once the command line is judged, before anything
  else is read (see "What is written").
  Because the run clears it, it may not be the root, `--out`, or the directory of `run.py`, hold
  one of them, or lie in a tree the run reads or writes (`conformance`, `tools`, and `api-docs` of
  the root, `conformance` of `--out`, the directory of `run.py`), by its own path or through a
  link; a `--work` that is something other than a directory is refused as well.
- `--timeout`: seconds one probe may run, above 0 and at most 600. Default 10.
- The probes to run are the ids on the command line and the ids in `--ids-file`, one per line.
  An id that is not `<Module>/<Area>/<name>`, an id given twice, an id that no probe of the tree
  has, and no id at all are refused before anything runs.
- `--input`: a batch of cases that the one probe asked for reads at run time ("Input"). With
  more or fewer probes than one, or a file that is not such a batch, nothing runs (status 2).
- There is no other option: `--help` and `-h` are refused like any option the run does not have,
  and the refusal carries the usage line.

The command line is judged whole (its options, `--root`, `--out`, `--work`, `--timeout`) before
the run creates or removes anything. No directory is made for a `--root` or `--out` that is not
there. When the command line is refused and still names a `--work` the run can use (given, or the
default below a root that is there), that directory is cleared as for any run and gets the report
of the refusal; otherwise the report is on standard output only and nothing is touched.

## The fonts of the app

The app holds the two test fonts of `ORACLE_ENV.json` and lists them in `UIAppFonts`, so they are
registered at launch. It also holds `LiberationSans-Regular.ttf` and `LiberationSans-Bold.ttf` of
`conformance/fonts/`, which are not listed there: a probe finds one with
`Bundle.main.url(forResource:withExtension:)` and makes a font from the file's URL. Their hashes are
pinned in `run.py`, outside the environment hash (DECISIONS.md, ADR-0296). The app of the app-tree run
is the same in this.

An answer in the cache is replayed while the probe's source and the environment hash stay the same
(`oracle/README.md`, "Cache"). A change of the unregistered fonts changes neither, so a probe that
depends on them is asked again only after its source changes.

## What the run does

1. Reads `ORACLE_ENV.json` and compares it with the machine: Xcode version and build, macOS version
   and build, Swift version, the pinned runtime (identifier, name, version, build, available), the
   pinned device type (identifier, name), the SHA-256 of both test fonts and of the unregistered fonts
   (`UNREGISTERED_FONTS` in `run.py`), and, if a device of the dedicated name
   exists, that it is the only one, is of the pinned type, and runs the pinned runtime. Any
   disagreement, and anything that cannot be observed (a tool that gives no answer, a runtime or
   device type for which `simctl` states no name, version, or build), stops the run with status 3
   before anything is built. The locale and time zone are checked when the host starts (see "Journal").
2. Takes the table of the whole tree from `tools/gen-registry` and the names of the classes that
   have a documentation page from `api-docs/*.json`; an `api-docs/` without such a file, or with
   no symbol of kind `class` in any of them, is a tree that cannot be used (status 2). The table of
   the whole tree lists its holdout probes, so the run has it written to
   `<work>/conformance/holdout/registry.json` and removes it once read. Copies the sources of the probes
   asked for to `<work>/stage`, and has `tools/gen-registry` write the table of that stage. The
   bytes copied are the bytes hashed for `source_sha256`.
3. Builds ProbeKit as a module and the app from `Sources/`, the table, and the staged probes, with
   `xcrun --sdk iphonesimulator swiftc`. The host force-loads the ProbeKit static archive so that
   source-set conformances discovered through runtime casts are linked into the app.
   When the build fails, every probe that has an error
   diagnostic in its source or in its row of the table is `build_error` with those diagnostics, and
   the app is built again without them. A failed build with an error that is about no probe (in
   the host, in ProbeKit, or with no place in a source at all), or with no error about a probe,
   makes no probe of that build `build_error`, whatever else the compiler said: the host is
   then built once without any probe, and when that build fails the run ends with status 4.
   Status 4 is also used for the repeated-failure limit described below.
   A failed build need not name every probe that does not compile (cycle 43: one of eight a
   build), so the number of builds does not depend on how many the compiler names: after the
   second failed build of the app, or the first that is not all about probes, the host is built
   once with each probe left by itself, up to eight such builds at a time, in a directory `alone`
   beside the app (`<work>/build`, or `<work>/conformance/holdout/build` in a run that names a
   holdout probe), which is removed afterwards. A probe whose build fails with error diagnostics
   that are all about it is `build_error` with those diagnostics, and they name its source in
   the stage, as the diagnostics of a build of all probes do. A probe whose build fails any
   other way (the linker, a compiler that crashes or gives no answer) is `build_error` as well
   when the host builds without any probe: its detail starts with a line that says so and goes
   on with all the compiler printed. When the host does not build without any probe the run
   ends with status 4, after every probe with diagnostics of its own was made `build_error`.
   The app is then built from the probes that build alone. Probes that build alone and not
   together (two that declare the same name) are decided by the builds after that: each one that
   fails makes at least one probe `build_error`, or ends the run with status 4 when no error or
   not every error is about a probe. A run with n probes has at most 2n + 3 builds of the host.
4. Creates the dedicated device if no device has its name, boots it, installs the app.
5. Runs the probes three times, each run a new process. A launch runs the probes in id order; a
   probe that ends the host (`crash`, `timeout`) takes no other probe with it: the host is launched
   again for the probes after it. Such a probe is not run again. A launch that `simctl` refuses
   is made again, three times in all: it is one for which `xcrun simctl launch` ends with a
   status other than 0 and nothing at all is where the journal belongs ("Journal"), as when
   `simctl` cannot set up the console and starts no process. Each such launch gets a plan with a
   token of its own and the same probes, no result is taken from it, and its console is in a log
   of its own below `logs/`, whose first line says `simctl refused` with the status and the
   attempt. Before retrying a status 17 refusal that names a console FIFO with `Error 17`,
   the run removes that FIFO if its name is `launch_console-<digits>-<digits>` directly
   in `tmp` under the dedicated device’s data path reported by `simctl list devices -j`.
   Other paths, symbolic links and entries that are not FIFOs are left alone. Hosts that crashed
   can leave a row of such FIFOs, so a refusal whose FIFO was removed is not one of the three,
   for at most 200 of them in one launch.
   When the third is refused too the run ends with status 4. It ends with status 4 at
   once, without another launch, when there is no journal of the launch's token and either
   `simctl` ended with status 0, or the host had to be terminated for running too long, or
   anything is where the journal belongs (a journal of another token, one that cannot be read,
   an empty one, an entry that is not a regular file): that host started, and may have run
   probes. The status does not tell a `simctl` that refused from a host that ended with a
   failure before it created its journal; that host ran no probe and is launched three times
   too, and its logs say `simctl refused` as well.
6. A probe whose three documents are the same bytes gets that document as its golden. A probe
   whose documents differ gets no golden and a line in `quarantine.txt`.
7. Removes the plan and the output of the last launch from the app's data container.

During building, twenty consecutive probes in id order with the same compiler diagnostic
text stop the run with status 4. The comparison omits locations, source excerpts and the
probe's own staged source path (including its set directory), id and generated function
names from placed diagnostics. For an unplaced
failure the remaining compiler output is significant too, after removing source locations and
excerpts (including multiline crash-trace range text), temporary object names and directory
paths, individual build directory numbers, mangled probe-name length prefixes, and stack
addresses and offsets. Individual builds are submitted in
batches of at most eight so later batches need not be built after the limit. During each
execution run, twenty consecutive crashes with the same `Fatal error: ProbeKit:` message
in the crashed probe's own console likewise stop the run with status 4. A different failure
or a probe without that failure breaks the streak. The report's error gives the count
and matching message, and probes whose outcomes have not been decided are reported as
`error` with the usual detail for a stopped run. No goldens are written on this stop.
The report includes `"repeated_failure": true` only for this stop, to distinguish it from
an execution failure and let the requesting flow repair the decided failing probes and
retry the area. The daemon carries this field into its result (oracle/README.md, "Result").

## Input

The interpreter of a differential fuzzer (PROMPT.md §7.7) is a probe that reads its cases at run
time, so that no case needs a build. `--input <file>` names them: a JSON object with a list
`cases` of objects that each have an `id` of 1 to 80 letters, digits, `_`, `.`, and `-`, no id
twice; `fuzz/minimize/README.md` ("Batch") states the rest, which the run passes on unread.

- Before every launch the run writes the batch, less the cases that have ended the host, to
  `Documents/oracle/input.json` in the app's data container and launches the app with the
  environment variable `NASHI_PROBE_INPUT` set to that file's path. A launch of a run without
  `--input` has neither: what is there under that name is removed first.
- The probe prints `NashiFuzz: case <id>` before it runs a case. When the host ends in the probe
  (`crash`, `timeout`), the id on the last such line of the probe's log names the case that ended
  it: the case is kept with that status and the log, and the host is launched again with the
  input less that case, in this run and the later ones, so that a case which ends the host takes
  no other case with it.
- The three documents are compared as for any probe, so they must be of the same cases: when a
  case first ends the host in a later run than the first, the three runs begin again without it.
- A host that ends in the probe outside every case (no such line, or an id that is no case of the
  launch) is the probe's own `crash` or `timeout`. So is the one after 100 cases have ended the
  host, or after more than 5 of them did so by running past `--timeout`: a batch like that is
  not isolated case by case, and the `detail` says so.
- The entry of the probe in the report has `cases`, an object that gives each case that ended the
  host its `status` (`crash` or `timeout`) and `detail`; it is there exactly when the runs were
  completed with `--input`, empty when no case ended the host.
- The golden is written as for any probe, below `--out`. Whoever asks with `--input` decides what
  becomes of it: the oracle daemon gives a fuzz batch an `--out` of its own and writes nothing
  into a worktree (`oracle/README.md`, "Fuzz batches").

## Holdout probes

A run names the holdout when one of these holds:

- an id it was asked for has an entry at `conformance/holdout/<id>.swift` of the root, or a
  holdout row in the table;
- an argument it refuses (something that is no id, an id that differs from a holdout probe's only
  in letter case, an option it does not have, the path of `--ids-file`) contains the id of a
  holdout probe of the root, that id with `_` for `/`, or the word `holdout`, in any letter case;
- `tools/gen-registry` refuses the tree with a message about the holdout, whatever was asked for;
- a golden under `conformance/goldens/_holdout/` is in the way of a public probe's outcome, or is
  replaced by its golden ("What is written").

Such a run keeps everything that names or quotes a holdout probe below `<work>/conformance/holdout/`,
a path the hooks keep implementers from reading (PROMPT.md §7.4): the whole report,
the logs, the staged sources, the table, and the build. `<work>/report.json` and standard error
then say of the holdout only which areas have a holdout probe without a golden and where the whole
report is ("Report").

Two places are shared with another unit and name a holdout probe outside such a path as long as
that unit reads them where they are:

- the report on standard output, which `harness/oracle-daemon` takes as the result of the run
  (`oracle/README.md`, "What the daemon does" 3);
- `<work>/shots/<id>/`, which the daemon fetches and names by that form (the same section, 3 and 5).

The quarantine line of a holdout probe is in `<out>/conformance/goldens/_holdout/quarantine.txt`,
below such a path, and never in `<out>/conformance/quarantine.txt` ("What is written"); the
comparator reads both lists (`tools/comparator/README.md`, "Where things are").

## Exit statuses

| Status | Meaning |
|---|---|
| 0 | every probe asked for has a golden from this run |
| 1 | the run finished, and at least one probe has no golden (`quarantined`, `build_error`, `crash`, `timeout`) |
| 2 | the request or the tree cannot be used (an option the run does not have, `--root`, `--out`, or `--work` is something other than a directory, a `--work` the run may not clear, a bad id, an unusable `ORACLE_ENV.json` or `api-docs/`); nothing was run |
| 3 | `ORACLE_ENV.json` and the environment disagree; nothing was written (PROMPT.md §7.2 item 6, then §3) |
| 4 | the run itself failed (the host does not build, the simulator refused, the repeated-failure limit was reached, something is in the way of a file to write, any other failure of the file system or of the program itself), or a probe is `error` |

No other status is a status of the run: a failure nobody foresaw is status 4 with a report whose
`error` names it, never a status of this table that means something else.

## Report

Printed on standard output and written to `<work>/report.json`, whatever the exit status and
even when the command line is refused, as long as it names a usable `--work`. When a report file
cannot be written (its name is taken by something that is not a regular file; a link is not
written through), the report on standard output says so in `error` and the status is 4:

```json
{
 "error": null,
 "exit": 1,
 "oracle_env_sha256": "<SHA-256 of the bytes of oracle/ORACLE_ENV.json>",
 "probes": [
  {"detail": "", "golden": "conformance/goldens/Foundation/Data/count.json", "holdout": false,
   "id": "Foundation/Data/count", "screenshots": [], "source_sha256": "<64 hexadecimal digits>", "status": "golden"}
 ],
 "report": 1
}
```

`error` is the message of a run that stopped (statuses 2, 3, 4), otherwise `null`. `probes` is
sorted by id and is empty when the run stopped before the probes were read. `golden` is there only
for the status `golden` and is relative to `--out`; `screenshots` are relative to `--work`. An
entry has `cases` only in a run with `--input` ("Input"), and `"keychain": true` only when the
probe's area runs in the host that may use the keychain (`../README.md`, "The keychain").

When the run names the holdout, that report is also `<work>/conformance/holdout/report.json`
(with the traceback at the end of `error` when the run failed in a way nobody foresaw), and
`<work>/report.json` differs from it: `probes` has the public probes only, `holdout_report` is
`conformance/holdout/report.json`, `holdout_failed_areas` is the sorted list of the `<Module>/<Area>`
that have a holdout probe asked for, or named by a refused argument, and left without a golden,
and `error`, when the run stopped, is the one sentence
`the run stopped; it names a holdout probe, so why is in conformance/holdout/report.json below --work`.
Standard error has that sentence and nothing else. (A refused command line that names the holdout
and gives no `--work` the run can use has no such file; the sentence then says so.)

The `detail` of a public probe differs between the two files in these ways and no other:

- a compiler note placed in a holdout probe is, in both files, one line that names the area,
  without the place and the source lines;
- in `<work>/report.json`, a line that names a holdout probe of the run (its id, its id with `_`
  for `/` as in its function name or a symbol made from it, or `<name>.swift`, in any letter
  case) is the line `[a line that names a holdout probe is in the whole report]`;
- in `<work>/report.json`, the log of a `crash` or `timeout` whose console lacks the line of the
  probe's own start, and which is therefore the whole console of the launch, is the line
  `[this log is the whole console of a launch that also ran a holdout probe; it is in the whole report]`;
  a log that starts at the probe's own start line is that probe's alone, because the probe ended
  the host;
- in `<work>/report.json`, the first line of an `error` that names a golden under
  `conformance/goldens/_holdout/` is
  `what an earlier run left for this id says the opposite of this run's outcome (<outcome>); the whole report names it`,
  except when the error is that this run's golden was written and the holdout golden it replaces
  could not be removed: then the first line, in both files, is
  `this run's golden was written, and the golden of an earlier run for the same id in the other set of probes could not be removed`,
  and `<work>/report.json` has that line alone;
- the `detail` of a `golden` whose golden replaced the holdout golden of the same id has, in both
  files, the first line
  `the golden of an earlier run for the same id in the other set of probes was replaced by this run's golden`,
  and in the whole report a second line that names the file removed; `<work>/report.json` has the
  first line alone.

A `detail` longer than 16000 characters is cut to its end, from the start of a line on, after a
line `[...]`; the first line of an `error` that names what an earlier run left is never cut.

| `status` | Meaning | `detail` |
|---|---|---|
| `golden` | three runs recorded the same; the golden was written | empty, or the lines that say it replaced the holdout golden of the same id ("What is written") |
| `quarantined` | the three runs did not record the same; a line was appended to `quarantine.txt`, or the holdout's list for a holdout probe ("What is written") | |
| `build_error` | the probe does not compile, or the host does not build with it; an API name or type in it is wrong | the compiler's diagnostics about the probe, or all it printed after a line that says no error is placed in the probe ("What the run does", step 3) |
| `crash` | the host died while the probe ran | what the host printed from the probe's start on |
| `timeout` | the probe ran longer than `--timeout` | the same |
| `error` | not the probe's doing: no row in the table, a document that is not the probe's result document, a golden that cannot be written, a golden or a quarantine line of an earlier run that says the opposite of this run's outcome, or the run stopped | what happened |

## What is written

- `<out>/conformance/goldens/<id>.json`, for a holdout probe
  `<out>/conformance/goldens/_holdout/<id>.json`: the bytes the host wrote, unchanged.
- `<out>/conformance/quarantine.txt`: one line `<id> oracle: 3 runs did not agree` appended per
  quarantined public probe that neither quarantine list lists yet; the file is created when it is
  not there. The line of a holdout probe goes, in the same form and by the same rule, to
  `<out>/conformance/goldens/_holdout/quarantine.txt` and never to `quarantine.txt`, whose words
  every role reads (PROMPT.md §7.4). The quarantine lines are written before any golden, and a run
  that cannot read or write either list stops with status 4 and writes no golden.
- `<work>/shots/<id>/<key>.png`: the screenshots of the first run, for the daemon to move to the
  bucket (PROMPT.md §7.8). Nothing below `--out` is an image. `<work>/shots` is there after
  every run, empty when the run kept none.
- `<work>/logs/`, `<work>/build/`, `<work>/stage/`, `<work>/report.json`; for a run that names a
  holdout probe, `<work>/conformance/holdout/` with `logs/`, `build/`, `stage/`, and `report.json`
  in it, and `<work>/report.json`.

What an earlier run left (`.claude/agents/nashi-implementer.md` R57):

- Below `--work`: `report.json`, a `report.json.tmp` or `report.json.<n>.tmp` that a run left
  unfinished, `logs`, `shots`, `build`, `stage`, and `conformance/holdout` are removed when the
  run starts, once its command line names a `--work` it can use ("Command line"), so what is
  there afterwards is of this run, whatever its status. One of these names taken by something that
  is not a directory (a link, a file, a FIFO) ends the run with status 4 and is neither removed
  nor written through; the others are cleared all the same. A report is written to
  `report.json.tmp` and renamed, and that file is removed when the report cannot be written.
- In the app's data container: `Documents/oracle/out` and `Documents/oracle/input.json` are
  removed before every launch, and the plan, the input, and the output of the last launch when
  the run ends; anything else there stays. An `input.json` that is not a regular file ends the
  run with status 4 and is neither removed nor written through.
- A golden is replaced only by the golden of a run whose three runs agreed. When a run gives a
  probe no golden (`quarantined`, `build_error`, `crash`, `timeout`) and a golden of an earlier run
  is in `--out`, the golden stays as it is, no quarantine line is appended, and the probe is
  `error` with a `detail` that names the golden and the outcome. When the three runs agreed and
  either quarantine list lists the probe, the list stays as it is, no golden is written, and the probe
  is `error` with a `detail` that names the list; for a public probe that the holdout's list names,
  only the whole report names it ("Report"). A probe is in one set, so the golden of the same
  id in the other set (`conformance/goldens/<id>.json` for a holdout probe,
  `conformance/goldens/_holdout/<id>.json` for a public one), left from when the probe was there,
  counts in both cases as a golden of an earlier run. For a holdout probe it also stands in the
  way of a new golden, since a probe that is or was public never moves into the holdout: when the
  three runs agreed and it is there, no golden is written and the probe is `error` with a
  `detail` that names it. A public probe is one that was moved out of the holdout when its holdout
  was drawn again (`.claude/agents/nashi-probe-author.md`), with its source unchanged: when its
  three runs agreed and neither quarantine list names it, the run writes its public golden from this run's document
  and then removes the holdout golden of that id, so that the id has one golden, in the set the
  probe is in, and the probe is `golden` with the `detail` that "Report" gives. Nothing is
  removed before the new golden is written: when the write fails, the holdout golden stays and
  the probe is `error`; when the removal fails, the new golden stays and the probe is `error`
  with a `detail` that names the file. The holdout golden is removed only through real
  directories spelled exactly so (`conformance`, `goldens`, `_holdout`, the module, the area) and
  only when it is a regular file spelled exactly so; a link, a file that is no directory, an
  entry that is not a regular file, or another letter case on that path stands in the way: the
  probe is `error`, and nothing is written or removed; such an entry on the path of a module's or
  an area's directory may hide the holdout golden of any probe below it, so it makes every public
  probe below it that is asked for `error` in the same way. Each of these makes that one probe
  `error`; the other probes of the run get their goldens and quarantine lines. Apart from that
  holdout golden, no golden and no line of the list is removed by the run, and no golden at all
  for a probe that this run did not run with three runs that agreed (PROMPT.md §2.3 items 3 and 4,
  §7.2). `write_golden` and `quarantine` of `run.py`, which the daemon also calls, do the same:
  they refuse the same cases with an error that names the file, and `write_golden` removes the
  holdout golden as the run does, returning the golden written and the golden removed. The daemon
  calls it for every probe of status `golden`, whether its outcome is new or replayed from the
  cache, which holds only outcomes whose three runs agreed for that source in that environment.
- A probe edited after its golden (ADR-0059). The daemon, writing an outcome `quarantined`
  (new or replayed from the cache) into the worktree that asked, quarantines the probe and
  removes its golden when all of these hold: the golden is in the probe's own set, it is a
  regular file reached as above, it is a JSON object whose `probe` is the id and whose
  `source_sha256` (64 hexadecimal digits) differs from the source that ran, no golden of the id is
  in the other set, and neither `conformance/PASSING.txt` nor the holdout's list names the probe
  (read as the comparator reads them, `passing_lists` of `tools/comparator/judge.py`). The line
  is appended first (`quarantine` of `run.py` with `replacing`, which checks the golden again with
  `changed_golden`), then the golden is removed; the probe is `quarantined` and its `detail` starts
  with the line `CHANGED` of `run.py`; when the removal fails, the line stays and the probe is
  `error` naming the golden. Every other case stays refused as above: a golden of this same
  source, one that does not say of which source of this probe it is, a probe a list names, a
  golden in the other set, a list that cannot be read. A refusal makes only that probe `error`,
  with a `detail` that starts `no quarantine line was appended:` and names its golden; the other
  probes of the job get their lines, goldens, and removals, so the result names every refused
  probe. A public probe refused for a golden in the holdout makes the result one of the holdout
  ("Result" of `oracle/README.md`). Only a quarantine list that cannot be appended to still holds
  back every golden and line of the job. `harness/commit-goldens` commits the removal beside the
  line. `run.py` itself, on the Mac, writes into an `--out` of its own and does not do this.

Nothing is written through an entry that is not what it should be. A component of a golden's path
that is a symbolic link or not a directory, a golden's name taken by something that is not a
regular file, and a name on the path that is there in another letter case make that probe `error`;
the same for either quarantine list or a directory on its path (a link, a directory, a FIFO,
another letter case) stops the run with status 4. `ORACLE_ENV.json`, a probe source, a test font, a journal, and a result document are read
only when they are regular files of at most 16 MiB.
The table of `tools/gen-registry`, which holds a row for every probe of the tree, may have 512 MiB.

## Plan

`run.py` writes `Documents/oracle/plan.json` in the app's data container before every launch:

```json
{"plan": 1, "run": "r1-l1-0a1b2c3d4e5f", "timeout_seconds": 10.0, "locale": "en_US_POSIX", "timezone": "UTC",
 "probes": [{"id": "Foundation/Data/count", "source_sha256": "<64 hexadecimal digits>"}]}
```

`run` is a token of letters, digits, `_`, and `-` that is new for every launch, also for one made
again after `simctl` refused ("What the run does", step 5). `timeout_seconds`
is above 0 and at most 600. An `id` is one `tools/gen-registry` takes from a path (its docstring,
"What fails"): module, area, and name of ASCII letters, digits, and `_`, the module and the area
starting with a letter. The host refuses a plan of another format, without one of the members,
with no probes, with an id that is not such an id, with an id twice, or with a digest that is not
64 lowercase hexadecimal digits: it exits with status 64 and writes nothing.

`plan` and `timeout_seconds` are JSON numbers, however they are written (`1` and `1.0` are the
same format), and the other members are strings, an array, and objects. A value of another kind in
any of these places is refused: `true` is not the number 1, `"1"` is not a number, `1` is not a
string, and `null` is none of them. The host takes each value's kind from the JSON text with
`JSONDecoder`, asking for a `Bool`, a `String`, or a `Double` and taking what it is given, and not
from the type or the casts of what `JSONSerialization` returns, which differ between Darwin's
Foundation and swift-corelibs-foundation (`.claude/agents/nashi-implementer.md` R58).
`run.py` holds the result document's `schema` to the
integer 1 in the same way: `true`, `1.0`, and `"1"` are not it.

The app is launched with `-AppleLocale <locale> -AppleLanguages (<language>)` and with the
environment variable `TZ` set to the time zone.

## Journal

The host removes `Documents/oracle/out`, creates it again, and writes
`Documents/oracle/out/journal.txt`, one event per line, each line on disk before the next thing
happens. The host also prints each line on standard error after `OracleHost: `.

| Line | When |
|---|---|
| `begin <run>` | first, with the plan's token; a journal that starts otherwise is not of this launch |
| `env {"locale": ..., "locale_expected": ..., "timezone": ..., "timezone_expected": ...}` | second: the identifiers of the current locale and time zone, and the identifiers the host gives the plan's locale and time zone (`null` for a time zone it does not know). The host makes the plan's time zone its default before it reports. |
| `stop environment` | after `env` when an actual value is not the expected one; the host then runs nothing |
| `start <id>` | before a probe runs |
| `done <id>` | after the probe's document and screenshots are written |
| `timeout <id>` | when the probe ran longer than `timeout_seconds`; the host then exits with status 70 |
| `missing <id>` | in place of `start` and `done`, when the registration table has no such probe |
| `end` | after the last probe; the host then exits with status 0 |

Probes run in the plan's order, one at a time, on the main actor, each started from the main run
loop. A journal whose last line is a `start` is that of a host that died in that probe. `run.py`
stops with status 3 when `env` shows a difference, and with status 4 when the journal is not of
this form.

## Output

- `Documents/oracle/out/results/<id>.json`: `Recorder.resultJSON(sourceSHA256:)` with the plan's
  digest, for every probe journaled as `done`.
- `Documents/oracle/out/shots/<id>/<key>.png`: the probe's screenshots.

`run.py` removes `Documents/oracle/plan.json`, `Documents/oracle/input.json`, and
`Documents/oracle/out` when the run ends.

## What has not been observed

The tests run `oracle/run.sh` against stand-ins for `xcrun`, `xcodebuild`, `sw_vers`, and
`codesign`, and the host's core on Linux. Until the daemon's run job exists, nothing here has run
on the Mac: `Sources/App/main.swift`, the `swiftc` command lines, the form of `simctl`'s output,
whether `-AppleLocale` and `TZ` give the host the pinned locale and time zone, and that
`JSONDecoder` refuses on the Mac the kinds the tests see it refuse on Linux, are unconfirmed.
A wrong guess shows as status 3 or 4 with the tool's own message, never as a golden.
