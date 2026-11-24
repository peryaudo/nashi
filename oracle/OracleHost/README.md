<!-- SPDX-License-Identifier: Apache-2.0 -->
# OracleHost and the oracle run

`oracle/run.sh` is the Mac side of the oracle (PROMPT.md §7.2). It builds `OracleHost.app`, a test
app of our own that holds ProbeKit, the registration table, and the probes asked for, runs it in
the iOS simulator, and turns what the probes recorded into goldens. Only the oracle daemon starts
it (PROMPT.md §4.5).

This file is the one statement of what the run shares with anything else (RULEBOOK R51): the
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
| `Sources/Core/` | the host without UIKit: plan, journal, watchdog, running a probe; the target `OracleHostCore` of `Package.swift`, tested on Linux by `Tests/` |
| `Sources/App/main.swift` | the UIKit entry point, compiled only on the Mac |
| `Tests/` | XCTest cases for `Sources/Core` (`HostPlanTests`, `HostRunTests`), run by `make test` |
| `pytests/` | tests of `oracle/run.sh` against stand-ins for Xcode's tools (`test_run.py`), and of the daemon's run job (`test_daemon.py`, contract in `oracle/README.md`), both run by `make lint` through `test_run.py` |

## Command line

```
oracle/run.sh [--root <dir>] [--out <dir>] [--work <dir>] [--timeout <seconds>]
              [--ids-file <file>] [<probe-id>...]
```

- `--root`: the tree to read: `oracle/ORACLE_ENV.json`, `tools/gen-registry`, `api-docs/`,
  `conformance/ProbeKit/Sources`, the probe trees, the test fonts. Default: the tree `run.sh` is in.
- `--out`: the tree to write goldens and quarantine lines into. Default: the root.
- `--work`: build products, logs, screenshots, and `report.json`. Default: `<root>/oracle/cache/run`.
- `--timeout`: seconds one probe may run, above 0 and at most 600. Default 10.
- The probes to run are the ids on the command line and the ids in `--ids-file`, one per line.
  An id that is not `<Module>/<Area>/<name>`, an id given twice, an id that no probe of the tree
  has, and no id at all are refused before anything runs.

## What the run does

1. Reads `ORACLE_ENV.json` and compares it with the machine: Xcode version and build, macOS version
   and build, Swift version, the pinned runtime (identifier, name, version, build, available), the
   pinned device type (identifier, name), the SHA-256 of both test fonts, and, if a device of the dedicated name
   exists, that it is the only one, is of the pinned type, and runs the pinned runtime. Any
   disagreement, and anything that cannot be observed (a tool that gives no answer, a runtime or
   device type for which `simctl` states no name, version, or build), stops the run with status 3
   before anything is built. The locale and time zone are checked when the host starts (see "Journal").
2. Takes the table of the whole tree from `tools/gen-registry` and the names of the classes that
   have a documentation page from `api-docs/*.json`; an `api-docs/` without such a file, or with
   no symbol of kind `class` in any of them, is a tree that cannot be used (status 2). Copies the sources of the probes
   asked for to `<work>/stage`, and has `tools/gen-registry` write the table of that stage. The
   bytes copied are the bytes hashed for `source_sha256`.
3. Builds ProbeKit as a module and the app from `Sources/`, the table, and the staged probes, with
   `xcrun --sdk iphonesimulator swiftc`. When the build fails, every probe that has an error
   diagnostic in its source or in its row of the table is `build_error` with those diagnostics, and
   the app is built again without them. A failed build with an error that is about no probe (in
   the host, in ProbeKit, or with no place in a source at all) ends the run with status 4, and no
   probe of that build is `build_error`, whatever else the compiler said.
4. Creates the dedicated device if no device has its name, boots it, installs the app.
5. Runs the probes three times, each run a new process. A launch runs the probes in id order; a
   probe that ends the host (`crash`, `timeout`) takes no other probe with it: the host is launched
   again for the probes after it. Such a probe is not run again.
6. A probe whose three documents are the same bytes gets that document as its golden. A probe
   whose documents differ gets no golden and a line in `quarantine.txt`.

## Exit statuses

| Status | Meaning |
|---|---|
| 0 | every probe asked for has a golden from this run |
| 1 | the run finished, and at least one probe has no golden (`quarantined`, `build_error`, `crash`, `timeout`) |
| 2 | the request or the tree cannot be used (`--root`, `--out`, or `--work` is something other than a directory, a bad id, an unusable `ORACLE_ENV.json` or `api-docs/`); nothing was run |
| 3 | `ORACLE_ENV.json` and the environment disagree; nothing was written (PROMPT.md §7.2 item 6, then §3) |
| 4 | the run itself failed (the host does not build, the simulator refused, something is in the way of a file to write, any other failure of the file system or of the program itself), or a probe is `error` |

No other status is a status of the run: a failure nobody foresaw is status 4 with a report whose
`error` names it, never a status of this table that means something else.

## Report

Printed on standard output and written to `<work>/report.json`, whatever the exit status. When
`report.json` cannot be written, the report on standard output says so in `error` and the status
is 4:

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
for the status `golden` and is relative to `--out`; `screenshots` are relative to `--work`.

| `status` | Meaning | `detail` |
|---|---|---|
| `golden` | three runs recorded the same; the golden was written | |
| `quarantined` | the three runs did not record the same; a line was appended to `quarantine.txt` | |
| `build_error` | the probe does not compile; an API name or type in it is wrong | the compiler's diagnostics |
| `crash` | the host died while the probe ran | what the host printed from the probe's start on |
| `timeout` | the probe ran longer than `--timeout` | the same |
| `error` | not the probe's doing: no row in the table, a document that is not the probe's result document, a golden that cannot be written, or the run stopped | what happened |

## What is written

- `<out>/conformance/goldens/<id>.json`, for a holdout probe
  `<out>/conformance/goldens/_holdout/<id>.json`: the bytes the host wrote, unchanged.
- `<out>/conformance/quarantine.txt`: one line `<id> oracle: 3 runs did not agree` appended per
  quarantined probe that the file does not list yet; the file is created when it is not there.
  The quarantine lines are written before any golden, and a run that cannot write them writes no
  golden.
- `<work>/shots/<id>/<key>.png`: the screenshots of the first run, for the daemon to move to the
  bucket (PROMPT.md §7.8). Nothing below `--out` is an image.
- `<work>/logs/`, `<work>/build/`, `<work>/stage/`, `<work>/report.json`.

Nothing is written through an entry that is not what it should be. A component of a golden's path
that is a symbolic link or not a directory, a golden's name taken by something that is not a
regular file, and a name on the path that is there in another letter case make that probe `error`;
the same for `quarantine.txt` (a link, a directory, a FIFO, another letter case) stops the run with
status 4. `ORACLE_ENV.json`, a probe source, a test font, a journal, and a result document are read
only when they are regular files of at most 16 MiB.

## Plan

`run.py` writes `Documents/oracle/plan.json` in the app's data container before every launch:

```json
{"plan": 1, "run": "r1-l1-0a1b2c3d4e5f", "timeout_seconds": 10.0, "locale": "en_US_POSIX", "timezone": "UTC",
 "probes": [{"id": "Foundation/Data/count", "source_sha256": "<64 hexadecimal digits>"}]}
```

`run` is a token of letters, digits, `_`, and `-` that is new for every launch. `timeout_seconds`
is above 0 and at most 600. The host refuses a plan of another format, without one of the members,
with no probes, with an id twice, or with a digest that is not 64 lowercase hexadecimal digits: it
exits with status 64 and writes nothing.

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

## What has not been observed

The tests run `oracle/run.sh` against stand-ins for `xcrun`, `xcodebuild`, `sw_vers`, and
`codesign`, and the host's core on Linux. Until the daemon's run job exists, nothing here has run
on the Mac: `Sources/App/main.swift`, the `swiftc` command lines, the form of `simctl`'s output,
and whether `-AppleLocale` and `TZ` give the host the pinned locale and time zone are unconfirmed.
A wrong guess shows as status 3 or 4 with the tool's own message, never as a golden.
