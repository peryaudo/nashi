<!-- SPDX-License-Identifier: Apache-2.0 -->
# Failure origin

After a failed landing, the root checkout's `harness/failure-origin [--version <n>] <id>`
reads the item's `.build/check.out`. The flow sets `NASHI_CHECK_OUTPUT`
to the exact path from [landing](land-result.md). Relative paths start
at the item worktree. Each invocation reads the report anew.

Exit 0 gives one JSON object on one line. Its groups, the arrays of
[the version asked for](#answer-versions), partition the original [check
signature](check-signature.md), including its redaction of sensitive
fields. Each array is sorted and may be empty.

```json
{"version":3,"item":[["tools/conform --changed Demo","Demo/One/p"]],"main":[["tools/license-check","missing notice"]],"varying":[],"repaired":[["tools/conform --changed Demo","Demo/Two/q"]]}
```

## Answer versions

The flow keeps its code for its whole run but calls the script of the root
checkout, so the caller names the version of the answer it knows with
`--version <n>`, before the other arguments, and the script answers in that
form. A call that names none gets version 1. A version that the script does
not know, or a missing number, exits 2 before anything is replayed. **A new group, or a changed meaning of an old one, is a new
version** (`FORMS` in the script, `ORIGIN_FORMS` in `harness/flows/fix.py`).
Fields that are not groups may be added to any version; a reader ignores
those it does not know.

| Version | Groups | `version` field |
|---|---|---|
| 1 | `item`, `main`, `varying` | none |
| 2 | `item`, `main`, `varying`, `listed` | `2` |
| 3 | `item`, `main`, `varying`, `listed`, `repaired` | `3` |

`listed` and `repaired` are absent when empty. In a form without the group
of a unit, the unit of [`listed`](#listed-units) or
[`repaired`](#failures-main-has-repaired-since) stands in `varying`, which
lays nothing on the item and asks no worker for a repair, and `unobserved`
names it with the reason. No unit of `item` is ever moved. Since the older
readers accept `unavailable` only with every unit in `item` or `listed`, an
answer with a moved unit gives that diagnostic in `record_error` instead.
The reader takes an answer without a `version` field as version 1, and
refuses one of an unknown version or with a group its version lacks; its log
says which condition the answer broke, without quoting a unit. The answer of
`--listed` has one form in every version.

`harness/check-signature` and `harness/land`, which the flow calls the same
way, since 2026-12-20: the form of `check-signature`'s answer is unchanged,
and `land` added the status `judge-unable` (2026-12-20), which the code of an
older commit refuses, and `anew`, which only a call with `--listed` gets.

The command checks the item branch and recognizes the commands of
`tools/check` before running them. Each failed command (but a
[build that is not replayed](#a-build-that-is-not-replayed)) runs once (a probe run
[by its areas](#narrow-replay-of-a-probe-run), test cases
[by themselves](#narrow-replay-of-test-cases)) in the
item worktree without a rebase or repair, and once in a new detached
worktree of `refs/heads/main`. Each replay loads and runs that checkout’s
`tools/check` in a separate process using the
[checkout worker protocol, version 1](preland-lints.md#checkout-worker-protocol-version-1).
The command builds main first with
`tools/build --build-tests`, counting that as the replay if the build
itself failed, unless all it runs on main are test cases by themselves. It repeats a script mode check by inspecting the file.
It removes the temporary worktree even after a failed build. Replay
output stays in memory.

Temporary checkouts live at `.worktrees/.origin-<pid>-<start>-<random>/main`,
where `start` is the owner process start time from Linux `/proc`. Both the
dispatcher and failure-origin remove abandoned checkouts and their Git
registrations at startup, preserving live owners even during concurrent
replays. Legacy `.origin-<random>` names are checked for live process use
through Linux `/proc`. A live failure-origin invocation that started before
a legacy directory was last changed may still own it while its worker is
starting, so cleanup preserves such directories until the owner exits.
Abandoned directories are removed before removing their Git registrations,
including locked registrations and partially deleted checkouts. The
dispatcher also cleans abandoned checkouts when cancelling an item.

## Failures main has repaired since

A unit that fails again on the item's tree and passes on main is not yet the
item's where main holds commits that the item's tree does not. The unit is
then replayed once more on the main commit the landing was based on, the
merge base of the item's `HEAD` and the replayed main commit, in a temporary
checkout like main's and by the same request as main's (the areas, the cases,
or the whole command; a command of cases that gives no verdict runs whole). A
unit judged by [its times](#a-probe-at-its-limit) runs its probes there as
often as on main and fails there where the rules lay it to `main`. A unit that
fails there too is in `repaired`: main had it and has repaired it. It asks
for no repair and writes no observation row. A `tools/build --build-tests`
that fails is a failure of that build unit, not a replay that cannot run. A
probe that the base lacks did not fail there.

Where that replay cannot be run, or leaves no result for a unit, the unit
stays with the item, and `base_unavailable` says why. Where main has not
moved (the merge base is the replayed main commit) there is no third replay.
[`without_replay`](#a-build-that-is-not-replayed) units and the answer of an
unavailable comparison are not replayed on the base.

## Listed units

A test that main lists as flaky never costs an item its run. When the
command starts, and again before it answers, it reads
`harness/flaky-tests.txt` of `refs/heads/main`, as the check does for the
[entries main added](check-signature.md#flaky-test-list). The list in the
item's tree has no say. Every entry of main's list counts but those whose
repair item is this item.

A unit is listed when its command and case are such an entry and the report
says the command exited with status 1. It is neither replayed nor put in
`item`, `main` or `varying`, and gives no observation row. The answer names
it in a `listed` array, which is absent when empty. A command whose units
are all listed is not replayed. Any other unit of the same command or run
keeps its own treatment. Hook tests, lints, builds and probes cannot be
listed, and a failure that names no case is never listed. A list that is
missing or cannot be read at either time fails the command with exit 2.

`harness/failure-origin --listed <id>` reads the report the same way and
replays nothing. It prints `{"listed": [...]}`, every unit of the report
that is listed now, which may be empty. The flow asks it about a saved report
when the branch returns to landing with the same patch-id (see [item
results](item-result.md#repeated-failures-after-repair-by-the-check-owner-adr-0122)).

## A build that is not replayed

The units of a failed `tools/build --build-tests` go to `item` without a
replay when all of these hold. They are the item's own, or come from its
meeting with main, which it repairs as well.

- The main commit the landing was based on, the merge base of the item's
  `HEAD` and `refs/heads/main`, is [recorded](#built-commits-of-main).
- The report's build ended with status 3, and its block holds the last
  line of a `tools/build` that ran to its end, `tools/build: build failed
  (<n> errors, <n> warnings; log <path>)`, with a log in the item
  worktree's `.build/logs/`.
- The block names an error of the Swift or C compiler at a file, line and
  column, or of the linker at a file. If the report cut its output, the
  cut comes after the first such line.
- Neither the block nor that log, with the `.progress` and `.package`
  files beside it, says that the machine failed the build: a signal (also
  as an exit status), the memory limit, a full disk, or a missing tool or
  library. Lines of source excerpts, which quote the source, do not count.

The answer then has `"without_replay": {"command": "tools/build
--build-tests", "commit": "<full id of the base>"}`. Every other failed
command of the same landing is replayed as below; if there is none, no
tree is checked out. In every other case the build is replayed too: a base
that is not recorded, a record that is missing or malformed (the latter
also gives `record_error`), or a build log that cannot be read.

## Built commits of main

`harness/land` records in the root checkout's
`harness/state/built-main.json` each commit of main whose build it has
seen succeed: the new main of a landing whose tip, in `make check` or in
the build after a rebase ([landing](land-result.md)), was built from the
same files the build reads (`BUILD_READS`). A
commit after a recorded one, with no difference from it in those files,
counts as recorded too, so commits of records, goldens or documents need
no entry. The file is a regular UTF-8 file with one JSON object of exactly
these fields, the last two hundred commits, oldest first, without repeats.

```json
{"version":1,"commits":["0123456789abcdef0123456789abcdef01234567"]}
```

`harness/land` writes it under the lock of `harness/commit-main` and
replaces it at once. A landing that finds it malformed starts it anew,
since every commit it adds was seen to build. It says so, or why it could
not write, in the `built_record` field of its result; the landing stands.
A record that names a commit the repository lacks is malformed to its
reader.

## Narrow replay of a probe run

A failed `tools/conform --changed` is replayed by running only the areas its
failures name, with the public and holdout probes of each, once on each
tree. The replay worker writes the areas to a temporary list in the
checkout's `.build/` and runs `tools/conform --smoke <list>`.
An `OVERFIT <Module>/<Area>` line names its area, and the run then has
`--area <Module>/<Area>`, so that the replay holds that area to the overfit
rule. The area fails again when the line, or another failure of it, comes
back. Where main has no probe of any area to be run there, in either set,
and the report has an overfit line, only the item tree is run: no tree of
main is checked out or built, and a unit that fails again is the item's.
A main that has the area is run as the item tree is. The result
stands for the original command, so the units, their redaction and the
ledger rows are those of the original signature. An area with no probes
in a tree has nothing to run there. A failure names an area through a
public or redacted probe, or through the holdout ratchet line of the area.

The whole command is replayed when:

- its exit status was not 1: a build failed or the run ended;
- its output holds a regression case, overfit lines of more than one area, a
  filter that matched no probe, a traceback or truncated output;
- a line identifies a unit in any other way, or no line names one;
- a named area has no probe directory in the item worktree;
- a unit that a narrow replay called varying at the item's previous landing
  fails again, since a failure that needs the probes of another area in the
  same process shows only there.

Other failed commands run as reported.

The last rule and `--recheck` read `harness/state/failure-origin/<slug>.json` in the root
checkout, format version 1: an object with integer `version` 1, integer
`landing` (the report's modification time in Unix nanoseconds) and string
arrays `varying`, `previous` and `main`, and optionally the object `timed` of
[a probe at its limit](#a-probe-at-its-limit). `varying` and `main` name the units,
by their second signature field, that narrow replays of that landing called
varying and `main`.
`previous` is the list read for it, which a second reading of the same
report uses again. A replay that is unavailable leaves the file unchanged.
A file that cannot be read or is not of this format makes every command
run whole, is replaced, and is reported in `record_error` with the prefix
`replay record: `, as is a failure to write it, which also removes the
older file.

## Narrow replay of test cases

The units of a `check-suites` command are replayed by themselves when every one of them that is not
[listed](#listed-units) is a named Swift case (`<Suite>.<test>`, with or without its module) or a
Python test ID ([check signature](check-signature.md#python-tests-of-testswiftpmbuildcommand)). Each
tree runs `tools/build --test --only <names>`, the command of `make test ONLY=`, which builds the
Nashi target and only the test programs that hold the cases. `harness/replay_cases.py`, taken from the
checkout it replays in, reads the log that the command's last line names. Where main runs nothing but
cases, it is not built whole first.

The whole command is replayed instead, on both trees, when:

- its exit status was not 1;
- its output in the report was cut or holds a crash (a signal, a `Fatal error:`, a test run that
  ended with a status other than 1) or a traceback. A traceback beside the line that says the Python
  tests account for `testSwiftPMBuildCommand` is a named test's own report and does not count;
- a suite ended without naming its failing case, or left no result;
- a unit is of another kind;
- a unit was called varying by a narrow replay at the item's previous landing;
- the item tree or the root checkout has no `harness/replay_cases.py`, or the
  [replay record](#narrow-replay-of-a-probe-run) cannot be read;
- a run of the cases, a [repeated one](#a-case-the-ledger-knows) among them, gave no verdict in either tree: a named case is missing there, a build or the
  run ended with a status other than 0 or 1, a named Swift case did not end, or a test run failed
  without naming a case;
- the ledger of observations, which a case that failed alone on the item and passed alone on main
  is looked up in, cannot be read, which is reported in `record_error`.

### A case the ledger knows

When a case fails alone on the item and passes alone on main, and the
[ledger](#unit-test-observations-version-1) has a row of it from the last seven days, one run on each
tree is not enough to call it the item's. A row is one of that case, from any item, whose `time_ns`
is at most seven days old. The nightly runs probes and no unit test, so its results, the ledger's
`nightly` rows, name areas and never a case.

Such a case runs by itself twice more on each tree, by the same command and kind of build, on the two
trees that are built already. If it failed all three times on the item and passed all three times on
main, it is the item's. If either tree gave both results, it is `varying` and is observed as such.
The whole command is not run for it in either case. A repeated run without a verdict leads to the
whole command on both trees, as a first one does.

A case that fails alone on the item and passes on main alone is otherwise the item's. A case that
passes alone on the item, or that its repeated runs call `varying`, is named in `seen_alone`, and the
replay record holds it, so that the next failure of it in this item runs whole.

### What a replay gave the verdict

An answer of replays has `"replayed": {"narrow": [...], "whole": [...]}`, which partitions the units
that were replayed by what decided them: `narrow` for a run of the areas of a probe run or of the
cases alone, `whole` for the command as reported, including one that ran whole after a narrow run.
Units of `without_replay` and `listed` are in neither. `seen_alone`, absent when empty, lists the
`varying` units that a narrow replay called so.

`repeated`, absent when empty, says for each case that [ran again](#a-case-the-ledger-knows), and was
judged by those runs, how often it ran and failed on each tree, the first run included:

```json
{"repeated":[{"unit":["<command>","Suite.testOne"],"item":{"runs":3,"failed":3},"main":{"runs":3,"failed":0}}]}
```

An `unavailable` answer has none of these fields, and an answer that replayed nothing has none.

On 2026-12-25 the replay of one XCTest case
(`UnimplementedTests.testMessageNamesTheAPIAndWhereItIsDeclared`) took 9 s on an item tree that is
built and 60 s on a fresh tree, about 70 s for both. The whole command on both trees took over 70
minutes for `SwiftUI/Toolbars` on 2026-12-24 (the item's figure).

## A probe at its limit

A probe whose time is close to its limit passes and fails by chance on either tree, so one repeat
does not lay it to anyone (ADR-0362, decision (5)). This applies to a unit of a `tools/conform
--changed` that is a public probe, or the area of a holdout ratchet line, when a probe of it ended
with the status `timeout`: in a replay on either tree, in the failed landing's own run, or, for a
public probe, as the report says. The probes of an area unit are the holdout probes of it that a run
called a ratchet violation. The times judge a unit only if each of these probes can be judged by
them: main has it, the item's replay recorded it, and no run of it failed by a value, the landing's
own among them. Else the whole unit is judged as before, and so is an area that an `OVERFIT` line
names.

Each such probe runs alone twice more on each tree, on the builds the replays made
(`tools/conform --alone`). Every replay run of it counts, the passed ones too: the first and the two
alone, on each tree. The landing's own run gives no time that counts. In order:

- a probe that failed by a value in any of these runs (not `PASS` and not by its time) is judged by
  the [classification](#classification) below;
- it is `main`'s if a run on main ran out of its time or came to 4/5 of its limit or more
  (8 of 10 seconds; `MAIN_PART` of `harness/failure-origin`, the one place that states it);
- else it is the item's if it ran out of its time in every run on the item;
- else it is `varying`.

A time that cannot be read, or a run that left no record on main, counts as at the limit. A unit of
several probes is the item's if one of them is, else `main`'s if one is. A record that cannot be read
is reported in `record_error` with the prefix `probe times: `; a replay on main with such a record
counts its probes as at the limit.

The answer has `timed`, absent when empty, one row for each unit so judged, with the counted
milliseconds of every run by tree, `null` for one that could not be read. A holdout unit's row is
`withheld` and has no times:

```json
{"timed":[{"unit":["<command>","Demo/One/p"],"item":[10002,10004,9100],"main":[10001,9000,8800]},{"unit":["<command>","Demo/Two"],"withheld":true}]}
```

The [replay record](#narrow-replay-of-a-probe-run) holds in `timed`, for each unit these rules called
`main`'s, the SHA-256 of its probes' ids. [`--recheck`](#rechecking-a-main-hold) calls such a unit
resolved only if every run of those probes on the new main ended below 4/5 of the limit. A probe
that the new main has quarantined (`QUARANTINED`) or no longer has does not keep it unresolved; one
that it has and that left no run or no readable time does.

### Probe run times, version 1

A run of `tools/conform --changed` or `--smoke` in a replay (`NASHI_PROBE_TIMES=1`, which
`harness/failure-origin` sets), a run of them in a landing (`NASHI_LANDING_HOLDOUT_REPORT=1`) in which
a listed probe ran out of its time, and every run of `--alone` appends to
`.build/conform/conformance/holdout/probe-times.jsonl` of its checkout one JSON object on a line for
each probe it judged, and for each ratchet violation of a probe it did not judge (`MISSING`), with
these fields. The file names holdout probes, so it lies where the hook
keeps implementers out. `harness/failure-origin` reads and removes it after each replay.

| Field | Value |
|---|---|
| `version` | the integer 1 |
| `set` | `public` or `holdout` |
| `id` | the probe's id |
| `result` | the judge's verdict (`PASS`, `FAIL`, ...) |
| `ratchet` | whether the run called it a ratchet violation |
| `timed_out` | whether it ran out of its time |
| `counted_ms` | its [counted time](../conformance/ProbeKit/Linux/README.md#the-time-of-a-probe) in whole milliseconds, or `null` where the host told none |
| `limit_ms` | the time it had |

## What the cases said

With `NASHI_RUN_DIR` set, as the flow sets it, the command keeps [what the
failed cases said](check-signature.md#what-a-failed-case-said) in the replays
that failed, in that run directory, which outlives the worktree and its logs.
`replay-<landing>-item.txt`, `replay-<landing>-main.txt` and
`replay-<landing>-base.txt` hold the lines of each tree. Each command's
lines follow a `$ <command>` line. The report's modification time in
Unix nanoseconds gives `<landing>`. Lines that name a holdout probe
of the item or the replay tree are withheld. A tree whose failed replays said nothing has no
file, and a later reading of the same report removes the one an earlier reading
left. A file that cannot be written is reported in `record_error` with the
prefix `what the cases said: ` and changes no verdict.

## Classification

- `varying` means the unit disappeared on the unchanged item, regardless
  of the replay on main, or that the [repeated runs](#a-case-the-ledger-knows)
  of a case gave both results on a tree.
- `main` means the unit failed again on both trees.
- `item` means it failed again on the item alone.

Only original units count. Units include the
[error line](check-signature.md#error-line) of a command that names no
details, so another error is another unit. Such a command
still fails if its replay names details. If a failed replay loses all
details of a command that originally named units, the comparison is
unavailable. A checkout, build or replay error also makes it unavailable.
In these cases the result includes a nonempty `unavailable` diagnostic,
all units but the listed ones go in `item`, and the flow tells each worker why.

```json
{"item":[["tools/build --build-tests"]],"main":[],"varying":[],"unavailable":"main build failed"}
```

Invalid item or report inputs, including duplicate or unknown commands,
give exit 2 with a diagnostic on stderr and no JSON. The flow rejects
an invalid result or a partition that disagrees with the original
signature. See [item results](item-result.md) for retry and blocking
rules. `harness/tests/test_dispatch.py` exercises both sides.

## Rechecking a main hold

The dispatcher starts `harness/failure-origin --recheck <commit> <item>`
with a full main commit ID, the item held and a nonempty JSON array of distinct check signature
units on standard input. It uses the same main checkout worker and
builds the pinned tree before replaying the commands. A `tools/conform --changed` is replayed by the areas
of its units only where each unit is a public probe of the pinned tree that
the `main` list of the held item's [replay record](#narrow-replay-of-a-probe-run)
names, so a narrow replay has shown it failing on main. Otherwise the whole
command runs: the failure may need another area in the same process, and an
area or a redacted name does not say what failed. The whole command also
runs without an item argument, or with a record that is missing or cannot be
read, the latter with a diagnostic on stderr. A failed command
without details provides no evidence that any of its named units passed.
The runner writes `{"resolved":true}` to its run directory's `result.json`
if every unit clears the check and `{"resolved":false}` if a unit remains
unresolved. An invalid request or an unavailable replay exits with a
diagnostic and leaves no result.

## Unit-test observations, version 1

`tools/check --flaky-commands` prints one JSON array of unique,
lexicographically sorted command strings eligible for quarantine.
`harness/flaky` uses this output. The observation writer uses
`tools/check --observation-commands`, which has the same format and
includes protected test commands such as `python3 harness/tests/test_dispatch.py`.
Neither query runs the judge or consults the quarantine list.

Every failed landing judged here contributes each varying case of a
command in the observation command list to
`harness/state/flaky/observations.jsonl`. Each JSON line has
`time_ns` (the failed report's modification time in Unix nanoseconds),
`item`, `branch` (the replayed item commit), `main` (the replayed
main commit), `command` and `case` (the test ID without sub-test
parameters). The sibling `observations.lock` serializes writers and
readers. Re-reading a landing report leaves its existing records intact.
If a regular ledger contains invalid lines, the first access replaces it
under the same lock, preserving valid records and the first valid record
for each landing and test. A writer includes the current landing's new
records in the replacement. Failure origin includes any command-list or
ledger error as `record_error` in the JSON step output and still returns
the classification. The flow includes these diagnostics in
`forPlanner.observationErrors` in the run result.
When sync repairs a ledger, it exits with an
error before updating the quarantine list or queue. The next tick reads
the repaired ledger.

When failure origin prepares rows for a landing, its answer includes
those rows as `observations`, including when writing them fails. The flow
retains the validated answer as a per-step `*.origin.json` record alongside
the command output. The dispatcher watch compares the expected identities
in these answers to the ledger. Each varying unit for which no row could
be prepared appears in `unobserved` as an object with the redacted
`unit` and a `reason`. The flow carries those entries to
`forPlanner.unobservedVarying` in landing attempt order.
Only commands eligible for [unit-test quarantine](check-signature.md) can
be listed by sync.

In the root checkout, `harness/flaky sync` uses observations from
the last seven days. Two distinct items confirm a case. Two landings
of one item confirm it when both observed branches leave the test and
the command's identifiable code scope unchanged since their merge base
with the observed main. After a repair removes a case, it takes new
observations on main at or after that repair to confirm it again.
The case that runs the Python tests is never listed.
Older records can still supply dates and item IDs when restoring a
listed test's repair line.

### Flaky repair records

When the item it lands is named as a repair item by main's test list,
`harness/land` adds an empty commit with one `Flaky-Repair-Record` Git trailer,
`{"landed":"<repair id>","commit":"<full commit id>"}`, and fast-forwards
through it. An entry that was on main before such a commit of its repair item
has outlived the repair. Sync removes it, does not queue the item again for it,
and, as after any removal, lists the test again only from observations whose
item branch and main both hold the removal. An entry added after the landing is
unaffected, and an item that ended without landing leaves no record.

Sync commits the quarantine list and the repair queue together. On
success it prints a JSON array of new listings grouped by repair,
with `repair` and `tests` fields. Each test has `command` and `case`.
`harness/flaky status` prints a JSON array of all committed listings,
each with `command`, `case` and `repair`.

The dispatcher loop owns the repair lines it queues. The planner may
reword goals and reorder these lines among process items. Every line
stays after the product items and deletion belongs to the loop's repair
workflow. While a test remains listed, sync restores a missing or closed
repair line.

## Checking varying units

`harness/flaky resolve <units-json> <revision> [--new-listings]` runs in the root
checkout. The input is a nonempty array of distinct units in the
[check signature](check-signature.md) format. It returns an object with
one boolean field, `resolved`.

In the default mode, the revision is the main base of the landing where
the units last varied. The field is true when every unit is on main's
applicable list or has a repair that landed after that base. Unit tests
match by command and case. A listing removed from main after that base
records a landed test repair.
Probes match their exact public ID or redacted holdout digest. A probe
repair landing covers its area and the probes on its scoped varying list.
An area-only failure cannot identify a specific listing. An unidentified
failure cannot release a hold.

With `--new-listings`, the revision is the item branch commit. The field
is true if any named unit is currently listed on main and was absent from
the list at the branch's merge base with main.

## Probe observations, version 1

The same ledger and lock also carry probe records with integer `time_ns`
and string fields `source` and `area`. A `landing` record for a varying
public `tools/conform` probe unit also has `probe`, its public ID. For
holdout failures the record gives the area alone, including when a check
report used a redacted probe token. `tools/conform` and the full
`tools/nightly` result contribute their varying areas with sources `conform`
and `nightly`. The dispatcher records the nightly result when it ends.
A scoped confirmation's conform observation uses `confirm` and does not
start another confirmation. The comparator reports ledger errors on stderr
and still returns the conformance record.

`harness/flaky sync [--seen <cursor-json>] [<deferred-area> ...]` also
reports the latest actionable observation for each area newer than the
cursor as a row with `area` and `time_ns`. The cursor maps each area to
its last completed observation time. The dispatcher tracks completed observations and starts one
`tools/nightly --confirm` run on main per eligible area, alongside item
runs and exclusive with any nightly or other confirmation. Starts for an
area are at least six hours apart. A failure leaves that area pending
for retry after the interval while other areas can confirm. The two confirmation events are described
in [dispatcher status](dispatch-status.md).

Sync reads the committed lists through the checkout-local
`tools/comparator/probe-repairs.py <commit>` process. It returns a JSON
array of `area`, `kind`, `repair` and proposed `line` objects, with
holdout information restricted to area names.

Sync queues a `Varying` fix per area on either varying list and a
`Quarantined` fix per area whose quarantine entries record disagreeing
oracle runs. Goals name public probes and indicate when the holdout has
some. The varying repair makes the Linux result steady on one tree,
through the source implementation in a listed area or through area
listing or a known gap in an unlisted area. It changes neither probes
nor goldens to achieve steadiness. The quarantine repair has the probe
author record observations that are steady on the simulator and obtain
a new oracle answer under §7.2, or documents why in known gaps.

New repair lines follow the last item. Any existing line with the repair ID
keeps its mark, dependencies, wording and position. After a varying repair
lands, the dispatcher schedules a confirmation. `harness/flaky probe-status`
returns all currently listed areas, kinds, repair IDs, and committed repair
lines (null if absent). The comparator's `--status` mode includes all listed
areas, with a `state` of `actionable`, `explained` (every remaining probe has
an applicable explanation), or `awaiting_judgment` (some remaining probes
await fresh judgment and none is actionable). It returns the proposed line
only for actionable areas and null otherwise. `harness/flaky probe-status`
uses the same state and replaces the proposed line with the committed line.
The dispatcher displays a missing backlog line only for actionable areas.

### Probe repair records (version 3)

Requeue only after a fresh judgment, subject to recorded explanations.

Main's first-parent history carries one `Probe-Repair-Record` Git trailer per
record commit. Its value is a JSON object in one of these forms.

- `{"landed":"<repair id>","commit":"<full commit id>","scope":"<full commit id>","base":"<full commit id>"}` is written by
  `harness/land` in an empty commit whose parent is the repaired tree. Main
  fast-forwards through both commits together. The scope is the revision
  that last changed the repair's backlog line, or the repaired tree for a
  landing without a backlog entry. The base is main immediately before
  the fast-forward. Version 1 landing records without a base still gate
  fresh judgments and carry no evidence of which paths the repair changed.
  A version 3 quarantine landing additionally carries `"explained": ["<public probe id>", ...]`,
  the sorted distinct IDs covered by the scope and still quarantined at landing
  that meet the explanation rule below. An empty array records that none qualified.
  Varying landings retain the version 2 form.
- `{"nightly":null,"measured":"<full commit id>"}` records a full nightly.
  For a confirmation, `nightly` is the comma-separated area selection. The
  measured commit is the nightly worktree's original HEAD, and the record
  commit's varying lists give the outcome for the measured areas.
- `{"oracle":["<SHA-256 of probe id>", "..."],"measured":"<full commit id>"}`
  records fresh quarantined results. `harness/oracle-request --area` adds
  `repair_measured` to the printed reply with the worktree's merge base with
  main at publication. The flow passes that value and the result path to
  `harness/commit-goldens`. The recorded hashes exclude cache hits and keep
  holdout identifiers out of the commit message.

Judgment commits can be empty because the same outcome can leave the
record files unchanged. For a probe without an applicable explanation,
sync queues it after a repair lands if the probe was absent from either
the repair's scope or the landing's list, or if a later applicable result
measured a tree that includes the landing. Nightly evidence
applies to varying probes and fresh oracle evidence applies to quarantined
probes. Both must identify a probe still listed.

A covered public probe stays out of the repair queue across later judgments
if the repair leaves its source and all of `Sources/` unchanged and the
repaired tree names it in `docs/known-gaps/<Module>/<Area>.md` for the
affected area. Sync also reads legacy entries in `docs/known-gaps.md`.
A gap entry is a top-level list item, table row, or paragraph that names
the full probe ID, or names the short name in the area's own file.
In the legacy file a short name must be paired with the area or repair ID
in the same entry. Sync compares
the matching entries and the probe's source and golden with the repaired
tree. Changing any of them makes the probe eligible again. An unchanged
explanation also survives a later repair for another probe in the area.
For quarantine, a version 3 record limits explanations to its recorded IDs.
Removal from the disagreement quarantine and subsequent relisting invalidates
the prior explanation even if the gap entry and probe bytes are unchanged.
A relisting already present at the latest repair follows that repair's fresh
judgment rule.
Holdout identifiers stay out of known gaps and retain the judgment rule
above.
