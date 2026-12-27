<!-- SPDX-License-Identifier: Apache-2.0 -->
# Pre-landing lint result, version 1

Before each landing, `harness/flows/fix.py` runs `harness/preland-lints <id>`
from the root checkout. The command requires a clean worktree before it
rebases the item branch onto main. The rebased worktree runs its own
`tools/check` command list and lint runner in a separate Python process.
The worker runs every command in `LINT` except the commands explicitly
listed in `LAND_ONLY_LINTS`. It uses the checkout environment sourced by
`make check`. The full check still runs all of `LINT`.

After rebasing, the report also includes `harness/private_text.py --range`.
This check reads each commit's message and additions relative to its first
parent. It uses main for the shared-text exceptions and the checked commit's
API inventory for ADR-0371. A later commit removing an addition does not clear
a refusal in the earlier commit.

The same process also runs the self-tests of `PRELAND_TESTS`, listed beside
`LAND_ONLY_LINTS` in `tools/check`, after the lints in the report's order.
They are entries of `TOOL_TESTS` and `RECORD_TESTS`.
Each runs only when `make check` would run it for the paths the rebased item
changed since it left main; `test_record_files.py` also runs, in both, for a
change to a build script under `Sources/`. `PRELAND_TESTS` holds self-tests
that each took at most five seconds of processor time, all at most thirty, by
one run of each on main, and `test_record_files.py` in any case. A test that
starts a build, needs the target or waits for the machine's clock stays out.
`test_hang_limits.py` scans only changed test files in prelanding. The worker
passes its changed-path array as a JSON file named by
`NASHI_HANG_LIMIT_TEST_PATHS` in that command's environment.
`make check` goes on running every one of these self-tests and scans all test
files for hang limits. A failed self-test is reported
and repaired as a failed lint is, with the same exit codes and failure units.
One whose every failed case is on the [flaky test
list](check-signature.md#flaky-test-list), as `make check` reads it, passes
with exit 0 (no case of `test_dispatch.py`, whole or one class, can be listed:
it tests the hooks), and its row starts with a `preland-lints: QUARANTINED (flaky):`
line. An invalid list found while a self-test fails adds a failed
`tools/check --validate-flaky-list` row.

The quick `tools/lint-integrity` check uses the SwiftSyntax declaration report
it already reads for each module. It compares each qualified public name against
that module's `api-docs` inventory, including the subclass's qualified name for
an override. The direct-entry rule excludes declarations marked `graphVisible: false`
in the [SwiftSyntax report](../tools/swift-decls/README.md), including underscored
and unavailable declarations omitted by the compiler's default symbol graph.
For modules whose sources or inventory changed, it also compares missing qualified
declaration counts by name against the merge base, retaining the existing
inheritance-based allowances only for omissions already present there. New
omissions report the declaring file, line and qualified name. The existing
integrity checks still run in full, and the compiler's symbol graph unit tests
remain part of landing.

Start uses `harness/preland-lints --rebase-only <id>` from the root checkout for
kept branches that lack main's tip, and for retries after repair. This mode
uses the same worktree and rebase checks and returns before linting. See the
[shared owner rules](item-result.md#resolve-rebase-conflicts-by-path-and-owner) for conflict routing,
retry timing and branch-tip records. When the owners resolve a conflict
during pre-landing lints, the flow runs the applicable Codex session checks
and Review before retrying the lints.

The flow sets `NASHI_REBASE_OWNERS=1` for the shared protocol. After
resolving and staging a stop it runs `--continue-rebase <id>`, which uses
the same rebase procedure and returns before linting. Each mode prints
one JSON object on one line. The exit code and `status` must agree.

| Exit | `status` | Other fields and flow action |
| --- | --- | --- |
| 0 | `clean` | Rebase-only or continuation mode completed. The flow can proceed. |
| 0 | `passed` | `output` identifies the successful run. Proceed to `harness/land`. |
| 1 | `failed` | At least one lint or self-test exited 1 and the rest exited 0 or 1, or the item’s `tools/check` failed to load. `reason` holds a bounded diagnostic tail of failed commands. Apply the routing and repeat rules below before retrying. |
| 1 | `conflict` | The flow receives `item` and `pending: true` with Git paused and any driver diagnostics from the [landing result](land-result.md). Standalone calls abort and report `item`, `paths` and `protected`. |
| 1 | `dirty` | Tracked changes or untracked files stopped the command before rebase and linting. Handle `item`, `paths` and `protected` as in [landing result version 1](land-result.md). |
| 2 | `error` | Report `reason` and, when available, `output`. A lint exit outside 0 and 1 takes precedence over any lint findings. |

Rebase errors use the cleanup, bounded and redacted diagnostics, and
`cause` rules in [landing result version 1](land-result.md). The flow
ends `blocked` for `git-lock`, `rebase-in-progress` or `merge-driver`
and gives the planner the reason. Other errors end `stuck` with the
reason and, when available, the output path. For lint execution errors,
`reason` identifies the commands that could not run and includes their
redacted diagnostic tail. If a failed lint ends the run because its signature
is invalid or repeated, the flow also includes its diagnostic tail. The tail
is limited to 1500 characters, plus the omission marker and error command
summary when applicable. Redaction precedes shortening.

`output` is the absolute path of a fresh file under the item's `.build/`.
It records each command, exit status and combined standard output and error.
The report starts with `preland-lints: report version 2` and ends with
`preland-lints: complete (N commands)`, where N matches the number of rows.
Rows keep the complete combined output with the same line escaping and
holdout redaction as `make check`.
If loading the item’s `tools/check` raises an exception or calls `sys.exit`,
the report instead contains one `$ tools/check (exit 1)` block with the
load diagnostic. The root judge redacts holdout names in both kinds of report.
The runner keeps a copy with the step under `harness/state/`, including
reports from lint execution errors, so it survives removal of the worktree.
An absent or invalid result stops the item as stuck. The two item flows exercise this contract in
`harness/tests/test_dispatch.py`.

For `failed`, use the [same owner rules as landing](land-result.md)
for every lint diagnostic.
A collision in the item's files naming any holdout area goes to the probe
author with the sealed report, followed by Oracle for the named areas.
Other collision diagnostics go to the file's owner.
When a sealed repair resolves the only diagnostic, the flow retries
Land after Oracle.

For remaining failures, compare the [failure units](check-signature.md) with
earlier lint failures in this run (ADR-0122). A report repeats if every
unit of the preceding lint failure remains or the set matches any
earlier lint failure. On the first repeat, tell the implementer
the preceding repair changed nothing of this failure. Two consecutive
repeats end the run stuck. A new failure starts a new streak. Lint
failures never consume the eight failed landings allowed in a run.
An invalid signature stops the run immediately.

## Checkout worker protocol, version 1

Both `harness/preland-lints` and `harness/failure-origin` use the client in
`harness/check_worker.py` to start the target checkout’s copy of that file.
The worker starts in that checkout with isolated Python, without site
initialization or bytecode writes. Its checkout search path contains only its
own `harness/` and `tools/`, in that order, plus Python’s standard library.
The worker and its subprocesses do not inherit `PYTHONPATH` or `PYTHONHOME`.

The worker takes one mode argument. For `preland-quick` it reads JSON
`null` on stdin and runs the quick lints and the
self-tests selected above. In-flight root drivers may still request `preland` with
the same input for the original three commands. For `item` and `main` replay
it reads a JSON object mapping each command in report order to its diagnostic lines. For a
`tools/conform --changed` the value may instead be `{"areas": ["<Module>/<Area>", ...]}`, a nonempty
array of distinct areas. The object may also have `"overfit"`, one of those
areas, which the run holds to the overfit rule. The worker then runs the probes of those areas alone
([narrow replay](failure-origin.md#narrow-replay-of-a-probe-run)) and returns the row under the
requested command. It may also be `{"probes": ["<Module>/<Area>/<name>", ...]}`, a nonempty array of
distinct probe ids, which the worker runs each by itself for [the record of their
times](failure-origin.md#a-probe-at-its-limit); a `main` request of such values and of `cases` alone
runs no build of its own before. For the `conformance/ProbeKit/check-suites` command of `tools/check` the value may
instead be `{"cases": ["<name>", ...]}`, a nonempty array of distinct Swift cases and Python test IDs.
The worker then runs those alone ([narrow replay](failure-origin.md#narrow-replay-of-test-cases)). A
row of such a run has status 0 or 1 as the whole command would, or 2 where the run gave no verdict. A
`main` request whose every value is `cases` runs no build of its own before. The worker also takes
`{"tests": ["<Python test ID>", ...], "whole": <bool>}`, which a root checkout's earlier
`failure-origin` sends. The worker validates replay
commands before executing any of them. It writes one UTF-8 JSON object on
one stdout line and exits 0 with empty stderr for each defined answer.
Replay uses the target checkout's [flaky test list](check-signature.md#flaky-test-list).
A quarantined replay returns a successful row with empty output for that command.

| `status` | Fields besides integer `version: 1` and `status` |
| --- | --- |
| `results` | `results` is an array of `[command, exit status, combined output]` rows. `preland-quick` returns the distinct quick commands in `LINT` order, then the selected self-tests in `PRELAND_TESTS` order. Legacy `preland` returns the three distinct commands in `PRELAND_LINTS`, in order. Replay returns exactly the requested commands in order. |
| `load-error` | `reason` is the diagnostic from loading `tools/check`. No lint or replay command was run. |
| `error` | `reason` describes a configuration or execution error in the worker. |
| `unknown-command` | Replay only. `reason` identifies a rejected command report. |

A command is a nonempty single-line string without leading or trailing
whitespace. An exit status is a JSON integer in −255 through 255.
Output and reasons are strings with no NUL, and reasons must contain
non-whitespace text. A duplicate field or command, missing or extra data,
wrong version, malformed answer, extra stdout, stderr, or nonzero worker
exit fails the judge. The worker has no result file to reuse. Its answer
stays in memory until the root judge writes its report.

## Checkout audit

- `preland-lints` loads its own checkout’s `land` for rebase and dirty-worktree
  policy. `land` loads the root hook’s policy and runs the item’s `make check`
  as a subprocess in the item checkout.
- `failure-origin` loads its own `check-signature` to read report data and
  redact names. It runs both the item and the detached main replay in their
  respective checkouts. The format readers in `check-signature` are root code.
- `run-flow` loads only the flows beside itself. The flows describe shell
  steps that start subprocesses in the checkout the step names.
- `carrier-areas` and `repair-sources` load parser code beside their own scripts.
  Their item worktree inputs are lists and Git data. The oracle daemon likewise
  loads its own oracle and comparator modules when it reads checkout data.
- The live case wrapper runs the selected regular test script in its own
  Python process. It resolves the script inside the current checkout and
  sets the script import directory before running it as `__main__`.
- The landing check and failure-origin ask the item checkout's
  `tools/lint-integrity --xctest-suites <paths...>` subprocess for a JSON
  array of sorted, distinct suite names from SwiftSyntax when a failure
  does not name its assertion file.
- `tools/lint-integrity` checks Python under `harness/` for new in-process
  load sites and module-path changes. Its own backlog check loads the
  `next-work` script beside it.

## Kept lint findings, version 1

`tools/lint_store.py` supplies the same eligibility and persistence code to
license-check, lint-integrity and gen-registry. Each tool keeps one entry file
per version under its own directory in `$XDG_CACHE_HOME/nashi/` or
`~/.cache/nashi/`. A version covers the check, its Python modules and the
toolchain and settings its findings use. Git must identify a regular file
with the same blob at the same path on main and in the index, with an
unchanged working copy. Files subject to Git conversions, assume-unchanged
or skip-worktree go through the fresh check.

The file begins with its tool's versioned header. Every subsequent line
contains the first 16 hexadecimal digits of the SHA-256 of the rest of the
line, a space, a key, a space and the tool's payload. The license format
starts with `nashi-license-store 1` and keeps its existing license facts.
`nashi-integrity-findings 1` keeps JSON syntax reports and memo findings.
`nashi-registry-declarations 1` keeps JSON arrays of declarations with
their kinds and byte ranges. Corrupt and duplicate entries are misses.
Replacement is atomic, and an unavailable store leaves the fresh check in
use.

Lint-integrity reads every source and memo it checks. Its syntax reports
depend on all Swift files in the module, so the report key covers the
ordered paths and their blobs. The store version covers the declaration
tool's sources, SwiftPM manifest, selected compiler, host SwiftSyntax and
SwiftParser libraries, and loader settings. These inputs identify the tool
across independently built checkouts. If any Swift input is ineligible, the
module runs through SwiftSyntax. Memo findings depend on the memo's text.
The check still validates the tree and recomputes naming, inheritance and
policy decisions.

Registry checking lists and reads every probe and validates size and UTF-8
on every run. It keeps successful public parses by blob and compiler
identity. For conditional compilation, the key also covers the probe path
and the default Linux module and header search trees. Conditional files
are parsed fresh when the search environment cannot be identified.
Protected inputs are parsed fresh on every run. The compiler still resolves
overloads and checks cross-file conflicts from the current declarations.
Registry generation uses its standalone path.

The full nightly bypasses all three stores before conformance writes its
record, on the clean measured checkout. It runs
`tools/license-check --no-store`, `tools/lint-integrity --no-store` and
`tools/gen-registry --check --no-store`.

## Repository lint measurements

The item measured the contents of main at
`5c7b137d8a96d941befcc0b9c7cda4e359658cfb` in its clean worktree, with HEAD
at that commit. The worktree's branch name adds the normal item check of the
nightly varying lists to lint-integrity. CPU seconds are user plus system
time, including child processes, from GNU time. Every baseline command
exited 0.

| Command | Run 1 | Run 2 | Run 3 | Run 4 | Run 5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| `tools/lint-integrity` | 41.13 | 40.69 | 37.35 | 39.47 | 36.46 |
| `tools/gen-registry --check` | 251.76 | 226.93 | 238.69 | 210.16 | 200.76 |
| `tools/thirdparty-similarity` | 1.00 | 0.76 | 0.93 | 0.85 | 0.68 |

The phase figures are means from process-CPU instrumentation of the same
baseline code. Integrity uses three profiles with nested read timing.
Registry and similarity use five profiles each. Profiling includes child
CPU and subtracts nested reads or verdict work from their enclosing phases.
Directory enumeration and file reads count as reading. Reads inside a
compiler subprocess are included in that subprocess's phase. The verdict
column includes orchestration and process overhead.

| Command | Total CPU s | Self-test | Reading | Work on files | Verdict |
| --- | ---: | ---: | ---: | ---: | ---: |
| `tools/lint-integrity` | 39.89 | 4.24 (10.6%) | 3.66 (9.2%) | 25.49 (63.9%) | 6.49 (16.3%) |
| `tools/gen-registry --check` | 224.43 | 0 | 3.91 (1.7%) | 219.34 (97.7%) | 1.18 (0.5%) |
| `tools/thirdparty-similarity` | 0.857 | 0 | 0.853 (99.6%) | 0 | 0.004 (0.4%) |

- Integrity's work on files includes Swift declaration reporting, source
  checks, memo checks, Python checkout-load inspection and the run-loop
  clock checks. Its fastest detailed profile spent 23.08 CPU seconds
  there. SwiftPM already kept the built SwiftSyntax helper. The lint
  recomputed its reports and memo findings on each invocation.
- Registry's file work includes Swift batch parsing and the individual
  compiler runs for conditional clauses. Across the four profiles that
  split the frontend calls, these used averages of 33.15 and 163.06 CPU
  seconds respectively, before Python extraction. Overload checks and
  conflict decisions count toward the verdict. The toolchain already
  reused its Clang module cache. Probe declarations were computed afresh.
  The self-test runs as a separate command.
- Similarity uses Git's main comparison and index to select candidates.
  On the unchanged checkout the default invocation tokenized and compared
  zero files. The comparison test suite runs separately. Similarity stays
  below the 20-second threshold and keeps its existing implementation.

For the cache comparison, the original scripts and the worktree commands ran
in alternation against the same checkout. The original scripts were saved
outside the tracked tree before editing. Each new command first filled a
private cache directory. The load readings are the Linux one-minute averages
at the starts of each old and new command. CPU seconds include the lints'
normal self-tests and child processes.

The first pair refilled the store after the executable eligibility check
changed the store version. The following pairs used the final warm store.

| Command | Pair | Old CPU s | Warm CPU s | Old load | Warm load |
| --- | ---: | ---: | ---: | ---: | ---: |
| `tools/lint-integrity` | 2 | 41.91 | 16.81 | 52.03 | 172.20 |
| `tools/lint-integrity` | 3 | 40.18 | 16.06 | 133.65 | 92.86 |
| `tools/gen-registry --check` | 2 | 251.80 | 54.45 | 141.19 | 150.99 |
| `tools/gen-registry --check` | 3 | 254.92 | 60.34 | 83.03 | 94.84 |

Using the lowest CPU time for each version in these pairs, warm integrity
took 40.0% of the old time and warm registry checking took 21.6%. Every
measured warm run was below half of its paired original run. All paired
commands exited 0. The fresh integrity and registry commands, shared store
tests, registry self-test and nightly regression tests also exited 0.

Those timings compare runs within one checkout. The entry-point tests
exercise reuse across two worktrees, including the same diagnostics with
an empty, warm, damaged or different-version store and with the store
bypassed.

### Integrity reuse in a second checkout

Both checkouts used the sources at `41d2ebd1b5` and the reviewed lint code
at `41adf58dd6`. The eligibility reference was main at `a327158aae`.
The SwiftUI sources that had diverged from that reference still required
fresh analysis. SwiftPM built the helper independently in each checkout,
and the binaries had different SHA-256 digests.

The first checkout filled an empty store in 45.45 CPU seconds. The second
checkout alternated `tools/lint-integrity --no-store` with
`tools/lint-integrity`, using the store filled by the first checkout.
Loads are the Linux one-minute averages at each command's start.

| Pair | Uncached CPU s | Warm CPU s | Uncached load | Warm load |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 48.99 | 22.22 | 233.66 | 173.26 |
| 2 | 43.00 | 21.91 | 234.16 | 145.30 |
| 3 | 42.53 | 20.87 | 133.20 | 123.32 |

The lowest warm time was 49.1% of the lowest uncached time. All commands
exited 0. The cache directory still contained exactly the single entry file
written by the first checkout, and its checksum was unchanged.

## Extra tests from the item and its last failed landing

After the regular pre-landing tests, the worker considers changed standalone
Python files from the tool, record and toolchain self-test command lists, plus individually
runnable self-test and landing-only lint failures that failure-origin assigned to the item
at the last failed landing of this run. Previously failing cases go first.
The selection excludes tests requiring the built target. Target-dependent
failure units and whole-file failures in the long test files are named in
the report and left to their ordinary check phase. A branch with neither
eligible changed tests nor eligible prior failures runs no extra tests. Changed
top-level fuzz test files run with unittest discovery restricted to their
filename. Changed comparator, Linux runner and verification test files
are named in the report and run with the conform self-test's shared
setup and memory limits.

For `test_dispatch.py`, `test_flaky_loop.py`, and `test_land_builds.py`, a
changed file contributes only changed classes, determined by comparing their
Python syntax trees to the merge base. Changes to local base classes select
their subclasses that have tests. A previous failure can contribute its
own case even when that class did not change. Tests already selected by
`PRELAND_TESTS` keep their existing selection and budget.

The extra commands run in sequence with a budget of 60 processor seconds
each and 180 processor seconds combined. The worker samples the process
tree's CPU use, including time used by children that their parent has waited
for. It stops commands at the sampled limit or when an extra invocation
has waited 180 elapsed seconds. Tests deferred by the budget are named in the
`tools/check --preland-budget` row and run in the ordinary check. That row
also records the extra processor seconds spent. The landing reports that
time as `phases.preland_extra_cpu_s`. Any actual failure uses the
ordinary pre-landing failure route and the canonical command's flaky list.
