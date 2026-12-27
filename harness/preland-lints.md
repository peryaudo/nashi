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
- `tools/lint-integrity` checks Python under `harness/` for new in-process
  load sites and module-path changes. Its own backlog check loads the
  `next-work` script beside it.
