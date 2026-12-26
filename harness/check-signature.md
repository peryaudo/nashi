<!-- SPDX-License-Identifier: Apache-2.0 -->
# Check signature, version 1

`harness/flows/fix.py` runs `../../harness/check-signature <output file>`
in the item worktree after a failed check or lint run. The file is a
regular UTF-8 file ending in a newline. The command reads the file anew
on every invocation and writes one JSON line on success (exit 0).

```json
{"units":[["tools/build --build-tests"],["tools/license-check","license-check: missing notice"]]}
```

`units` is a nonempty sorted set of distinct arrays of nonempty strings.
Every array starts with the failed command. A second string identifies
one failing probe, area, regression case, test case, suite or lint line.
If the report identifies none, the second string is the command's
[error line](#error-line); without one the command alone counts as one unit.
Repeated diagnostics for one unit count once. Each field naming a
holdout probe under the shared `holdout_names.py` rules becomes
`sha256:` followed by the lowercase hexadecimal SHA-256 of its UTF-8
bytes. The flow compares these redacted units. After a landing it also
checks the [failure origin](failure-origin.md) partition against them
before naming units in a repair prompt or planner result.

- `tools/check` prints a `$ <command>` header for each failure and a
  matching `make check: FAILED (status <nonzero>): <command>` line.
  Its final `make check: FAILED: ` list must match those commands in
  order, separated by `; `. Successful output outside these blocks
  contributes no units.
- `harness/preland-lints` writes one `$ <command> (exit <code>)` header
  per row of the [pre-landing lint report](preland-lints.md), followed by
  that command's output. Only exit 1 contributes units. All other commands
  must have exited 0. The version 2 report's completion line must match the
  number of command headers. Earlier reports have no version or completion
  line and contain the three original worker commands, optionally followed
  by `harness/holdout-names-check`. When loading the item’s check fails,
  the report contains a single `$ tools/check (exit 1)` row.

## Failure lines

For commands whose lint output is split by line, Python unittest progress,
separators, timings, and result summaries contribute no units. A failing or
errored test contributes its case ID. Its traceback and any accompanying
lint self-test failure summary contribute no additional units. `tools/check` normalizes the unittest transcript before truncating lint
output. The pre-landing report keeps complete redacted output, and the
signature reader and failure replay apply the same rules to its transcript.

### What a failed case said

After the names of the failed cases, `check-suites` prints what each one said,
from the whole log, each line after `case said: ` (`harness/case_said.py`):

- for a Python test, its blocks of the runner's report, from the `FAIL:` or
  `ERROR:` line to the next rule after the traceback, whatever the message
  holds; in a report cut off before that rule, to the next `tools/build: `
  line;
- for a Swift case, its `error:` lines, each with the lines of its message up
  to the next test or runner line;
- where the Python tests do not account for `testSwiftPMBuildCommand`, the
  blocks of the report beside that case's error lines.

A case has at most 40 lines, with the first and the last kept and the count of
those left out between them, and all cases together at most 400. Short
messages leave their share to long ones; where there is no room for every
case, the last line counts those left out. A line over 4000 characters is cut
in its middle, and control characters are written as escapes.

No such line names a unit, gives an error line or counts as a crash. A line
that names a holdout probe is withheld, as other output is. `tools/check`
keeps these lines, after the last `check-suites: ` line of the command's
block, outside the length to which it cuts the other output.

### Progress and tracebacks

A progress line states how far a build is or how long something took,
so it differs from run to run and is never a unit. It is a Swift build
step or completion line (`Build complete! (0.52 secs)`), a `conform:`
line on the parts of a build, or a line with an elapsed time (`in`,
`after` or `took` a number of time units, or that number in
parentheses). A lint's Python traceback contributes its exception's line
only, and a chain of tracebacks that of the last one. An exception's line
is a unit even when it states an elapsed time, with each such number
written `<n>`; both judges write a lint's that way.

### Build output

A command that builds a Swift package first prints the build's lines before
its own. SwiftPM's package warnings (`warning: '<package>': ...`, with the
indented paths under them), its notice that it waits for another instance
and its progress lines, bracketed ones included, are never units or error
lines. In output that holds a `Build ... complete!` line, the compiler's
warnings, notes and remarks before it, with their source excerpts and
footnotes, are none either. A build that failed keeps its error lines.
`tools/check` drops these lines and the terminal escapes from a failed
command's output before truncating it, except from the live app-scenario
command's, and the signature reader and failure replay apply the same rules.
`harness/tests/build-output/` holds recorded outputs, which
`harness/tests/test_check.py` tests against.

### Error line

A failed command other than a lint that names no test, probe or area has
as its error line the exception's line of its last Python traceback.
Without one it is a compiler's error diagnostic (`<file>:<line>:<column>:
error: ...`) or a linker's `undefined reference to` or `multiple
definition of` line: of several, the first in sorting order, among those
with a relative path if there are any. Without any of these it is the last
line. Blank lines, progress lines, source excerpts, `$ ` command lines,
warnings and notes, `harness/limited: ` notes and `make check:` markers are
passed over, as is the summary `tools/build` ends with and any line that
names a holdout probe. The error line loses what is local to one run:
elapsed times become `<n>`, directories `<path>/`, temporary names `tmp<id>`, and addresses
and long hexadecimal or digit ids `<id>`. A lint whose lines all
contribute nothing counts by its command alone.

A replay that loses the names of a command which had them is unavailable
to [failure origin](failure-origin.md), and a replay with only an error
line never shows that a command's held units passed.

For `tools/api-docs-check --check`, lines starting with
`api-docs-check: main: ` report merge-base findings outside the item's
ownership. Lines starting with `api-docs-check: later than oracle: ` list
entries excluded by the pinned iOS version. Neither contributes failure units. The checker and
`harness/check_details.py` share these prefixes.

`conformance/ProbeKit/check-suites` reads the full build log even when
the tests exit unsuccessfully. It reports each distinct failed XCTest
case once, using both case results and assertion diagnostics. A suite
diagnostic identifies the class immediately after `the suite`.

```text
check-suites: failed test case ExampleTests.testFirst
check-suites: the suite ExampleTests did not pass (log /path/to/build.log)
check-suites: the build log shows no result for the suite OtherTests; is its test target still in Package.swift? (log /path/to/build.log)
```

The lines above give the names `ExampleTests.testFirst` and `OtherTests`.
A suite diagnostic of any kind adds no name when the same command names a
failed case of that class, by `failed test case` or an XCTest line. The
class is the second-last dot-separated part of the case name. A suite
without a named case counts by its own name. A required suite also fails if it ran zero tests or
skipped them all. On a failed test run the check includes other XCTest
classes seen starting or reporting results. The gateway's diagnostics
and 40-line tail can repeat a name without adding a unit.

For a failed command, `tools/check` keeps the last 20000 characters
after stripping trailing newlines. Before that tail it prints every
earlier failure line in order, then one line starting with
`make check: ... earlier output omitted ...`. A failure straddling the
cut stays whole at the start of the tail. The [error line](#error-line)
of a command that names nothing is kept before the marker like a failure
line, so a report and a replay's complete output give the same unit. A
fragment of ordinary output
continues on the marker line. The reader ignores that line, even for
lints. Output within the limit has no marker.
The live app-scenario command retains its complete diagnostic instead.
The scenario runner shortens the Xcode output before adding the app state,
unmatched requests, standard error, crash reports and failed-wait snapshot.
Those records remain intact even when their combined length exceeds the
ordinary tail limit. The same redaction and indentation rules apply.

Both judges indent command output beginning with `$ ` or `make check:`
by one space so nested command traces stay inside their block. A line
naming a holdout contributes only its redacted failure fields, one per
line, prefixed with `FAIL: ` outside lints. A redacted probe is written
as `FAIL: <Module>/<Area>/sha256:<digest>`, where the digest covers the
full probe identifier. If the area itself needs redaction, its digest
replaces `<Module>/<Area>` in both the failure and the conform summary.
The reader uses the area to exclude a matching summary from the units,
then keeps only the probe digest. A failed area with no named failure
still contributes its own unit. The judges and the reader share the
rules in `harness/check_details.py`.

## Sealed landing reports for probe authors

During a landing, `harness/land` sets `NASHI_LANDING_HOLDOUT_REPORT=1`.
For each checked prefix with holdout ratchet violations, `tools/conform`
creates a fresh ignored file in
`conformance/holdout/.holdout-names-landing-*.txt`. It contains one distinct
`<Module>/<Area>/<name>` per line in UTF-8, terminated by a newline.
The filename suffix before `.txt` uses letters, digits, underscores and
hyphens. The regular file and its parent directories cannot be symlinks.
The IDs in the report must belong to exactly the areas that reference
the file. A landing's diagnostics retain only the area and report path.

```text
RATCHET a holdout probe of Demo/Example that passed no longer passes; report: conformance/holdout/.holdout-names-landing-example.txt
```

The public signature still uses the area as the unit. Replay does not
need to write a sealed report. The flow reads the report from the worktree
to compare probe identities across landings and passes the path only to
the probe author for repair. Missing or malformed reports stop the flow.
The run record never copies the sealed report.

## Sealed overfit records

During a landing, when the pass rates of the item's area differ by more than
10 points with every public probe counted, `tools/conform` creates a fresh
ignored file `conformance/holdout/.holdout-names-overfit-*.txt`, under the
rules above for names and file kinds. It holds one line:

```text
<Module>/<Area>: public <passed>/<judged>, <n> named gaps, holdout <passed>/<judged>; <which>
```

`<which>` is `both differences exceed`, which fails the check, or
`only the first difference exceeds`, which does not. No output names the
file, and no tool of the flow reads it.

## Flaky test list

`harness/flaky-tests.txt` is a regular UTF-8 file. Each entry is the
exact check command, the case ID from this signature, and the repair
item ID, separated by tabs and terminated by a newline. Empty lines and
lines beginning with `#` are comments. A command and case pair is unique.
A repair item ID has the form `<Module>/<name>` or `harness/<name>`.
Each of its two parts begins with an ASCII letter or digit and may also
contain underscores, periods, plus signs, and hyphens.
Python unittest failures name the method and its qualified class and
method in parentheses. The additional parenthesized subtest parameters
are omitted from the ID.

Eligible commands come from the check's unit tests and tool self-tests,
excluding tests of the hooks. Build, lints and probes are protected.
The check and integrity lint both validate the list. The check also
compares entries against main. The flaky loop adds entries on main and
only the named repair item can delete an entry. The ADR-0161 repair
landed before this list was introduced, so the initial list is empty.

Every selected test runs. An eligible command that exits 1 and reports
at least one failing case counts as passed if every failing case is listed.
Listed are the entries of the branch and, read once every command has
run, those that main has added since the branch left it, less the ones
the branch itself repairs: a case listed during a check does not fail it.
The check prints `make check: QUARANTINED (flaky): <command>: <ids>`,
with IDs sorted and separated by comma and space. This line has no
failure block and yields no signature units. Replay applies the same
rule to each tree. A mixed failure keeps its full failure block. An
XCTest suite failure that summarizes a named failing case of that suite
does not count as an additional case. Missing, empty or fully skipped
suites remain failures.

A failed check repeats no listed case with the build of a Work step
([build kinds](build-kinds.md)). It reads main's list once more, just before it
decides, by the same rule. Cases that main listed during the repeat are
quarantined then, and if none is left the check passes; each of them is named in
a line `make check: listed on main late in the check: <command>: <ids>`.

### Check run record, version 1

A check that fails writes `.build/check-run.json` in its worktree if every phase
and command it had to run for the change ran to a verdict: no build failure
left the unit tests and probes out, no judge was unable and no oracle answer is
awaited. It is a regular UTF-8 file with one JSON object of exactly the integer
`version` 1 and `failed`, the nonempty array of the failed commands in the order
of the report's `make check: FAILED: ` line.

```json
{"version":1,"failed":["conformance/ProbeKit/check-suites ExampleTests"]}
```

The check removes an earlier run's file when it starts. `harness/land` reads it
to [continue a failed check](land-result.md#a-failed-check-that-is-continued).
`harness/listed_check.py` is the one implementation; `test_flaky_tests.py` and
`test_land_listed.py` test against this section.

### Python tests of testSwiftPMBuildCommand

The XCTest case `NashiBuildTests.testSwiftPMBuildCommand` runs
`Tests/NashiBuildTests/run_tests.py`, which runs every Python test of that
directory, each in a process of its own except that a class with a class fixture
shares one, as many at once as the compilers have threads and then, one by one,
those its list `APART` names. It writes what a process printed when that process
ends, each test followed by its time, and the report of the whole run last. A
process that dies, or reports nothing for `HANG_LIMIT` seconds, fails the tests
it had not finished, or all it held if it had finished them; they are test
failures like any other. It ends with status 0 if all pass. If every failure or error is a
test method, it writes one line per failed test and a completion line with
their number to standard error and ends with status 1.

```text
nashi-python-tests: failed test_x (test_build.BuildTests.test_x)
nashi-python-tests: complete: 1 failed, each named
```

A failed subtest counts as its method. A module that cannot be imported, a
failed class or module setup, an `APART` entry that names no test of its module,
a number of processes that cannot be read or a full run of no test gives status
2 and no such lines. `--only <module.Class.method>...` runs those tests alone, with the
same lines; a requested test that does not exist is not run.

`check-suites` lets these tests stand for the Swift case only when the log
holds one completion line that agrees with the failed lines, the case has
exactly one assertion failure, that of status 1, and every test runner that
`tools/build` reports as failed ran its XCTest tests to the end and ended
with status 1. It then prints the marker and each test ID, and omits the Swift
case and the line saying its suite did not pass:

```text
check-suites: python tests account for NashiBuildTests.testSwiftPMBuildCommand
check-suites: failed test case test_x (test_build.BuildTests.test_x)
```

With the marker, only the `check-suites: ` lines of the output name units, so
the log's diagnostics and tail add none, and the marker is kept when the output
is truncated. A crash, a run that was killed or an unnamed failure gives no
marker, and the Swift case is a unit of the failure. That case cannot be
listed as flaky, so an unnamed failure is never excused. The repair item of a
listed Python test is `harness/flaky-<Class>`.

## Run record

After validating the signature, the flow copies its JSON line verbatim
to `<step>.judge.units.json` beside `<step>.judge.out` in
`harness/state/runs/<slug>/`. Both use the step of the failed landing
or lint run. The copy precedes replay, repeat detection and repair, so
it includes every unit even when no repair follows. The driver also
hashes any line in the report copy that still names a holdout. The
dispatcher moves the whole run into `harness/state/history/`.

Missing, unreadable, incomplete or conflicting reports, duplicate
commands, reports without failures and unreadable probe trees give
exit 2 with a diagnostic on stderr and no units. The flow stops on
an invalid answer. `harness/tests/test_dispatch.py` exercises the
command and the flow.
