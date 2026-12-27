<!-- SPDX-License-Identifier: Apache-2.0 -->
# The oracle daemon's run job

`harness/oracle-daemon` is the one process that sends work to the Mac (PROMPT.md §4.5). Its `run`
job takes probes of a worktree to the Mac, has `oracle/run.sh` run them there (§7.2), writes the
goldens and quarantine lines into that worktree, and moves the screenshots to the bucket (§7.8).
`harness/oracle-request <probe-id>...` queues such a job and waits for its result.

This file is the one statement of what the daemon shares with its requesters
(`.claude/agents/nashi-implementer.md` R51): the
job, the result, and the exit statuses. Each has a number that rises with every incompatible
change. What the daemon shares with the Mac side (the command line, exit statuses, and report of
`oracle/run.sh`) is stated in `oracle/OracleHost/README.md`; the result document, the place of a
golden, and the line format of `quarantine.txt` in `tools/comparator/README.md`.

| Convention | Sections | Version |
|---|---|---|
| Job and result | "Job", "Result", "Exit statuses" | `result` 1 |
| Cache | "Cache" | `cache` 1 |
| Fuzz batch | "Fuzz batches" | `fuzz-batch` 1 |
| App tree | "App tree" | `result` 1, snapshot `schema` 1 |

## One queue

For ordinary requests there is one queue, `oracle/queue/` of the root worktree, and one daemon, `harness/oracle-daemon`
of the root worktree, whichever worktree asks. `harness/oracle-request` of any other worktree
(an item worktree, `.worktrees/<slug>`) writes its job there and names its own worktree in it.
The daemon holds `harness/state/oracle.lock`, which holds its process id. At every job boundary it
exits cleanly if its executable has changed or a checkout verification requests a turn. A waiting
request starts the current daemon again. The `oracle-handoff.lock` is held exclusively by checkout
verifiers; a shared daemon checks it without blocking before starting a job. The owner records its
PID and Linux process start time in `oracle-handoff-owner` while holding `oracle.lock`, so a verifier
can distinguish an older daemon that cannot yield from an owner that implements the handoff.

### Shared service launch, version 1

The request launches the shared service with `bash -c '. "$1" && exec "$2"'`
and the arguments `oracle-daemon`, the absolute root `harness/env.sh` path,
and the absolute root `harness/oracle-daemon` path. After sourcing the
environment the launcher execs the daemon with no additional arguments.
Item reapers recognize both forms when draining adopted descendants
and leave the shared service running across item completion and cancellation.
A daemon command with arguments such as `--forget` belongs to its caller.

## Job

`oracle/queue/<id>.json`:

```json
{"id": "<letters, digits, _ and ->", "kind": "run", "probes": ["Foundation/Data/count"], "worktree": "/absolute/path"}
```

`probes` is a list of probe ids, or the one path of a fuzz batch ("Fuzz batches").
For `--area`, the optional `area` field preserves the requested `<Module>/<Area>` alongside
the expanded ids. The requester holds a shared lock on the root worktree's `oracle` directory
from the registry check through expansion and publication. A discard holds the exclusive lock through source removal.
The job remains outstanding until its queue entry leaves.

`worktree` must be a worktree of this repository. The probes are looked up there, in
`conformance/probes` and `conformance/holdout`, when the job runs, not when it was queued.

## What the daemon does

### App tree

`harness/oracle-request --kind app-tree --app-source main.swift` asks for the key window of a
single-file Swift UIKit application, with either a top-level or `@main` entry point. The source
must be a nonempty regular UTF-8 file of at most 16 MiB. The job has `kind: "app-tree"`,
`probes: []`, `worktree` and `source` (the source text read when queued), alongside the usual `id`.
The daemon sends the source, ProbeKit, the API class lists, pinned environment and app-tree runner
to the Mac. It starts `oracle/OracleHost/run.py --app-tree --root tree --work work/app-tree`
so that the existing process check also recognizes app-tree runs. The runner builds and signs the app with the same simulator target and environment
checks as the probe host. A linked capture constructor schedules a main-thread capture of the first
key window once it exists. The app must create a key window within 30 seconds of launch. The
capture uses ProbeKit's snapshot node writer, laying out the existing window without resizing it.
The app uses bundle identifier `dev.nashi.OracleAppTree`, distinct from the probe host. The runner
uninstalls any earlier installation before starting, then uninstalls its app after capture or failure,
so the app starts with a fresh data container and cannot leave state in the probe host's container.
No golden or cache entry is written.

The daemon and Mac runner share this result format (version 1). A success has `result: 1`,
`ok: true`, `exit: 0`, `schema: 1`, `source_sha256`, `oracle_env_sha256`, and `tree`, the root
snapshot node defined in `conformance/ProbeKit/README.md`, "Snapshots". A failure has
`result: 1`, `ok: false`, `exit` (2 unusable input, 3 environment mismatch, 4 execution failure),
and `error` (a diagnostic). The daemon adds `id` and `kind` to the returned result. Requester
timeouts and service failures follow the existing statuses 5 and 6; timed-out app-tree jobs
are removed from the queue like ping and env jobs.

`python3 harness/tests/test_oracle_app_tree.py` checks the request and daemon contract locally.
When the app-tree runner, request, capture sources, pinned environment, ProbeKit sources or minimal
app fixture change, `make check` also runs `python3 harness/tests/test_oracle_app_tree.py --live`.
It builds the minimal app fixture with a window and view and asserts the returned tree's class,
color and geometry. As in probe snapshots, the class list controls which class names are recorded,
including the window's class. The daemon accepts the ProbeKit numeric strings
`"NaN"`, `"+Infinity"` and `"-Infinity"` in snapshot numeric fields, as defined
in `conformance/ProbeKit/README.md`, "Snapshot node".

The live judge uses `oracle-request --kind app-tree --checkout-daemon --app-source <file>`.
When the daemon script differs from main's, this verification mode passes the same app-tree job
object to the checkout's daemon on standard input, before it has been installed on main.
When the script is identical, the judge uses the ordinary queue. If a pre-app-tree daemon answers
that the job kind is unknown, the requester retries the same source through checkout verification.
The checkout daemon requests an exclusive turn, takes the normal root `oracle.lock` after the
shared daemon finishes its current job, handles just that app-tree job and returns its result on
standard output. Shared daemons do not start another job during the turn. For the one-time transition
from a daemon without handoff support, the verifier holds the existing queue publication lock so
the old daemon can finish the already published jobs without new jobs replenishing them. It retires
the verified old process only when the queue is empty, using a Linux pidfd to avoid PID reuse.
This single-job verification mode has no queue entry and never handles other jobs. The request waits
up to its `--timeout` for the turn and result, and reports 6 if that deadline or the continuous Mac
outage limit expires. The live judge records the source and pinned environment digests on success;
exit 6 parks the item as `waiting-for-oracle` through the landing result (harness/land-result.md),
while an actual tree or build failure fails the judge.

### Probe runs

1. Reads from the worktree what the Mac needs: `oracle/ORACLE_ENV.json`, `oracle/run.sh`,
   `oracle/OracleHost/run.py` and `Sources/`, `tools/gen-registry`, `api-docs/`,
   `conformance/ProbeKit/Sources/`, both probe trees, and `conformance/fonts/`. Names that start
   with `.` are left out. Anything else that is neither a directory nor a regular file of at most
   16 MiB (a symbolic link, a FIFO), on the way to these or below them, refuses the job. The bytes
   read are the bytes hashed and the bytes sent.
2. Replays the answers that still apply under "Cache" below.
3. For the rest: asks the Mac whether an earlier run is still going (then the job waits, as it
   does while the Mac is unreachable), puts the tree at `$ORACLE_REPO_DIR/tree`, runs
   `tree/oracle/run.sh --root tree --out out --work work`, takes the report from its standard
   output, and brings back `out` and `work/shots` in one archive, removing both on the Mac in the
   same step. Nothing else is taken from the Mac.
4. Holds the report to what was sent: the hash of `ORACLE_ENV.json`, each probe's set and source
   hash, the place of each golden; a golden must be the probe's result document. A probe that
   fails this is `error`.
5. Uploads every screenshot the report lists with `tools/r2 put`, unless `tools/r2 exists` says
   the key is there (status 0; a status other than 0 or 1 is a `screenshot_error`), to `shots/mac/<oracle_env_sha256>/<probe id>/<source_sha256>/<key>.png`. The
   image exists on Linux only inside the archive and, while it is uploaded, as one file; both are
   below `oracle/cache/` and are removed when the job ends, however it ends.
6. Appends the quarantine lines to the worktree's `conformance/quarantine.txt`, for a holdout probe
   to `conformance/goldens/_holdout/quarantine.txt`, which the hooks keep from implementers
   (PROMPT.md §7.4), so that no holdout id is ever in the public list; then writes the
   goldens to `conformance/goldens/<id>.json`, for a holdout probe
   `conformance/goldens/_holdout/<id>.json`, with the writers of `run.py` and so by its rules on
   entries that are in the way. When the quarantine lines cannot be written, no golden is. A
   quarantined probe whose golden in its own set was made from another source, and which no list
   of passing probes names, loses that golden after its line is written (ADR-0059; the rule and
   its refusals, each of which fails only its own probe, are in `oracle/OracleHost/README.md`,
   "What is written").

## Cache

Results are cached by probe id, the SHA-256 of the probe source, and the SHA-256 of the bytes of
`ORACLE_ENV.json` (PROMPT.md §4.5). For a probe of an area that runs in the host that may use
the keychain ("The keychain") the key names that host too, so an answer of the ordinary host is
asked again; it still counts as an answer the probe once had. The statuses `golden`,
`quarantined`, `build_error`, `crash`, and `timeout` are cached; `error` is not, and neither is a
probe with a screenshot that could not be uploaded, so that asking again captures it again. A
cached result is written into the worktree that asks exactly as a new one is.

Only a `build_error` entry also stores `area_sha256`. Another file in the same module can cause
the error, so replay requires an exact match for every public and holdout probe in
the same `<Module>/<Area>`, including probes omitted from the request or already cached.
The daemon sorts the snapshot's pairs `[repository-relative source path, source SHA-256]` by
path and hashes the UTF-8 bytes of Python's `json.dumps` of that list with SHA-256. Only the
digest goes into the entry. If it is missing or differs, including after a probe is added,
removed, renamed or edited, the daemon builds the probe again and replaces the entry at the
same key with the new cacheable answer. Changes in other areas leave the entry usable.

Before an entry that lists screenshots is used, `tools/r2 exists` is asked for each key. When one
is no longer in the bucket (objects expire after 30 days, §7.8), the entry is not used: the probe
runs again, its screenshots are captured and uploaded again, and the new outcome replaces the
entry. `tools/r2 exists` ends with 1 only when the bucket answers HTTP 404, with 3 for any other answer
than 200 or 404 and with 4 when no answer came, each with a diagnostic. On a status other than 0
or 1 the cached outcome is used, the probe is not run again, and it gets a `screenshot_error` that
carries the status and the diagnostic, which makes the job's status 4.

An entry is `oracle/cache/results/<key>.json`, for a holdout probe
`oracle/cache/conformance/goldens/_holdout/<key>.json`, where `<key>` is the SHA-256 of the JSON
array `[1, "<id>", "<source_sha256>", "<oracle_env_sha256>"]` as Python's `json.dumps` writes it,
with a fifth element `"keychain"` for the host that may use the keychain:

```json
{"cache": 1, "detail": "", "document": "<the golden's text, or null>", "holdout": false, "id": "Foundation/Data/count",
 "oracle_env_sha256": "<64 hexadecimal digits>", "screenshots": ["shots/mac/..."], "source_sha256": "<64 hexadecimal digits>", "status": "golden"}
```

An entry that is there and is not this (not a regular file, not JSON, of another probe, a document
that is not the probe's result document) makes the probe `error`; removing the file runs the probe
again. Nothing else that the run reads (ProbeKit, the host, `api-docs/`) is part of the key: a
golden in git does not change with them either.

For `tools/conform --discard`, the root daemon's `--forget <id>` removes all entries for the
id in both sets and returns `{"forgotten": <count>}` as its entire reply. With
`--if-ended <source-sha256>`, the count must be positive. The daemon first checks that no
outstanding job names the probe or its area. It verifies the key of every entry before
trusting the id, then considers answers for this id and source across both sets and all
environments. The newest file modification
time in nanoseconds marks the last write. A cache hit leaves that time unchanged. At least
one matching entry must exist and every entry tied for newest must say `crash` or `timeout`.
Refusal exits 2 and removes nothing. Read failures identify the cache entry
by its hashed filename where valid, and say why it could not be checked.
An unlink failure says which file failed, the filesystem error, and how many
entries were already removed. The comparator forwards the daemon's diagnostic.
Cache diagnostics omit probe IDs and arbitrary JSON keys and filenames.

At daemon startup, unreadable or invalid entries move into uniquely named
directories beneath `oracle/cache/rejected`. Rejected holdout entries stay
beneath the existing private cache directory. The daemon logs what it moved
and why. If an entry still cannot be read when a discard runs, the daemon
refuses before removing any entry. Codex probe authors request cache removal
through the broker protocol in [agent-step.md](../harness/agent-step.md).

## Result

`oracle/results/<id>.json`, printed by `harness/oracle-request`.
For a completed area request the printed reply also carries the measurement
revision described in [probe repair records](../harness/failure-origin.md#probe-repair-records-version-1-adr-0183).

```json
{
 "ok": false, "exit": 1, "error": null, "result": 1, "id": "<job id>", "kind": "run",
 "oracle_env_sha256": "<64 hexadecimal digits>",
 "probes": [
  {"id": "Foundation/Data/count", "holdout": false, "source_sha256": "<64 hexadecimal digits>", "status": "golden",
   "detail": "", "cached": false, "screenshots": [], "golden": "conformance/goldens/Foundation/Data/count.json"}
 ]
}
```

`ok` is true exactly when `exit` is 0. `error` is the message of a job that stopped, otherwise
`null`; `probes` is sorted by id and is empty when the job stopped before the probes were read.
`status` and `detail` are those of the report of `oracle/run.sh`. `golden` is there only for the
status `golden` and is relative to the worktree. `screenshots` are keys in the bucket.
`screenshot_error` is there when a screenshot of the probe is not in the bucket, or cannot be
asked for there, and says why; `screenshots` then lists only the keys known to be in the bucket.
`cached` is true when the probe was not run for this job.

A repeated-failure stop (oracle/OracleHost/README.md, "What the run does") has exit 4
and the additional field `"repeated_failure": true`. Its `error` gives the count and
matching diagnostic. The repair flow sends the decided crashes and build errors to the
probe author, then requests the area again. The undecided probes have status `error`
and are left for that next request. Other stopped runs have no such field.
As for missing goldens, the flow warns when a failing id recurs with unchanged committed
area probe trees and stops when it persists across two consecutive repairs
(harness/repair-sources.md).

A job that names at least one holdout probe has its result, in the form above, in
`oracle/results/conformance/holdout/<id>.json`, a place the hooks keep implementers from reading
(PROMPT.md §7.4): the ids of holdout probes, and the diagnostics and logs that quote their
sources, are nowhere else. `oracle/results/<id>.json`, which `harness/oracle-request` prints, then
has `ok`, `exit`, `result`, `id`, `kind`, and `oracle_env_sha256` of that result, an empty
`probes`, the path of the full result as `holdout_result`, and as `error` either `null` or a
sentence that points there. The repeated-failure flag, when present, is also reflected there.
Its diagnostic and count remain in the full result. A job that stops before its probes are looked up names none, and its
result is not moved.

Before queuing a run, the requester runs `tools/gen-registry --check` on the whole worktree.
If that check refuses the tree, the requester writes and prints a version 1 result itself
with status 2, empty `probes`, null `oracle_env_sha256` and the diagnostic in `error`.
For probe ids equal ignoring case, the diagnostic names both public ids. If any member is
held, it gives only the area and the holdout tree path. For conflicting top-level declarations
in an area, it names the two public ids and the declared name. If either probe is
held, it gives only the area and the path of a fresh report under the worktree's holdout
directory. A command-line error or an empty area still gives no result.
The repair flow in `harness/flows/fix.py` uses the result path to route exit 2 to a probe
author and retry the area after repair.

## Exit statuses

The `exit` of the result and the exit status of `harness/oracle-request <probe-id>...`:

| Status | Meaning |
|---|---|
| 0 | every probe asked for has a golden in the worktree |
| 1 | at least one probe has no golden (`quarantined`, `build_error`, `crash`, `timeout`) |
| 2 | the request or the worktree cannot be used (a bad id, an id twice, an id no probe or both sets have, a worktree of another repository, an entry that is not a file where one is needed); nothing was run |
| 3 | `ORACLE_ENV.json` and the Mac disagree (PROMPT.md §7.2 item 6, then §3) |
| 4 | the run itself failed, the repeated-failure limit was reached, a probe is `error`, or a screenshot could not be uploaded (a launch that `simctl` refuses is not yet a failure: `oracle/OracleHost/README.md`, "What the run does", step 5) |
| 5 | `harness/oracle-request` could not do its work, or the daemon it started ended with a failure while no daemon holds the lock; the job is then taken off the queue, and the message carries the end of `harness/state/oracle-daemon.log` (not a status of a result) |
| 6 | no result in time: the Mac is unreachable or busy, and the job stays queued (not a status of a result) |

## Fuzz batches

A run job whose one id is `fuzz/<Module>/batches/<name>.json` (a name of 1 to 80 letters, digits,
`_`, and `-`) runs a batch of a differential fuzzer (PROMPT.md §7.7), so that
`harness/oracle-request fuzz/<Module>/batches/<name>.json` puts a batch into the oracle queue.
The file is a batch of that module as `fuzz/minimize/README.md` ("Batch") states it, in the
worktree that asks, and `fuzz/<Module>/Interpreter.swift` of that worktree is the probe that runs
it. Such an id beside any other id, a path of another form, a file that is not such a batch, and a
file or an interpreter that is not a regular file reached through real directories are refused
with status 2, and nothing is sent.

What the daemon does differs from a run of probes in this:

1. The Mac gets no probe of either set: the tree it is sent holds the interpreter as its one
   probe, `conformance/probes/<Module>/Fuzz/Interpreter.swift`, an empty holdout, and the batch
   as `oracle/fuzz-input.json`; `oracle/run.sh` is given `--input` for it and `--timeout 120`,
   the time one launch of the whole batch may take (`oracle/OracleHost/README.md`, "Input").
2. Nothing is written into the worktree: no golden, no quarantine line. The document the three
   runs agreed on is in the result.
3. The outcome is held to the batch: the document is the interpreter's, with the header record
   and then one record `case <id>` for each case that did not end the host, in the batch's order,
   and the cases named as having ended the host are cases of the batch. An outcome that fails
   this is `error`.
4. The cache entry is `oracle/cache/fuzz/<key>.json`, where `<key>` is the SHA-256 of the JSON
   array `[1, "fuzz", "<Module>", "<source_sha256>", "<input_sha256>", "<oracle_env_sha256>"]`
   (the first member is the number of this convention) as
   Python's `json.dumps` writes it: the bytes of the interpreter, of the batch file, and of
   `ORACLE_ENV.json`. The same batch is never run twice, whatever its file is called. The entry
   holds `fuzz-batch` (the number of this convention), `module`, the three digests, `status`, `detail`, `document`, and `cases`; the
   statuses cached are those of "Cache", and an entry that is not this makes the batch `error`
   until the file is removed.

The result has an empty `probes` and the member `fuzz`:

```json
{
 "ok": true, "exit": 0, "error": null, "result": 1, "id": "<job id>", "kind": "run",
 "oracle_env_sha256": "<64 hexadecimal digits>", "probes": [],
 "fuzz": {"batch": "fuzz/Combine/batches/b1.json", "module": "Combine", "input_sha256": "<of the batch file>",
          "source_sha256": "<of the interpreter>", "status": "golden", "detail": "", "cached": false,
          "document": "<the result document's text, or null>",
          "cases": {"s4": {"status": "crash", "detail": "<what the host printed>"}}}
}
```

`status` and `detail` are those of the interpreter in the report of `oracle/run.sh`, and `cases`
its cases that ended the host, each `crash` or `timeout`. The exit statuses are those of the
table above with "the batch has a document" for "every probe has a golden": 0 for `golden`, 1 for
`quarantined`, `build_error`, `crash`, and `timeout`, which are of the batch as a whole, 4 for
`error`. A job that is refused, or that stopped before the batch was read, has no `fuzz`.

## The keychain

An app can use the keychain in the simulator when it carries an application identifier and a
keychain access group. Three kinds of app of ours carry them: the variant of the probe host, the
app of an app scenario and the app of a launch log, and an app-tree app asked for with
`harness/oracle-request --kind app-tree --keychain`. Both values are
`NASHIORACL.<bundle identifier>`, where `NASHIORACL` stands where a team's identifier would.
They are written to an entitlements property list below the run's work directory and linked into
the executable's `__TEXT,__entitlements` section (`ld -sectcreate`), where Xcode puts them for a
simulator build. Nothing is signed with them, so no account, team, certificate or profile is
used, and nothing on the Mac changes outside the working directory and the simulator. An
Xcode build gets the linker arguments as `OTHER_LDFLAGS`, with `ENABLE_DEBUG_DYLIB=NO` (the
launched executable then holds the section) and an empty `CODE_SIGN_ENTITLEMENTS`.

The areas whose probes run in the host variant are `KEYCHAIN_AREAS` of
`oracle/OracleHost/run.py`, which the daemon reads as well: `Security/GenericPasswords`. The host
of every other area is built as before. A job with probes of both builds and runs the ordinary
host first and then the variant, whose work directory is `<work>/keychain` (below the holdout's
directory for a run that names a holdout probe). The report's entry of a probe that ran in the
variant has `"keychain": true`; the daemon refuses an answer of the other host than its own list
gives the area.

The keychain of the dedicated device is emptied with `xcrun simctl keychain <udid> reset`, which
removing an app does not do: before each launch of the host variant, which then runs one probe,
and before each app scenario, launch log and `--keychain` app tree. A keychain that cannot be
emptied ends the run.

`Tests/KeychainApp` is the app whose launch log records that `SecItemAdd`, `SecItemCopyMatching`
and `SecItemDelete` work (`Tests/KeychainApp.recorded-launch.json`: each gives 0, and a read before
the add or after the delete gives -25300). It also leaves an item behind, which a later recording
must not find. The live app-tree judge records the calls in the probe host itself, with a host probe
(below), and in an app-tree app built as that host is linked.

`harness/oracle-request --kind host-probe --app-source <probe.swift>` runs one probe source in the
host variant of the first listed area, under the id `<area>/hostRecording`, on the Mac as any probe
runs, three times. The source declares `probe_<Module>_<Area>_hostRecording`. The job has
`kind: "host-probe"`, `probes: []`, `worktree` and `source` (the text read when queued). No probe
of the worktree is sent, and no golden, quarantine line or cache entry is written. A success is
`{"result": 1, "ok": true, "exit": 0, "source_sha256", "oracle_env_sha256", "document"}`, where
`document` is the result document a golden would hold (`tools/comparator/README.md`). A probe
without a golden, or a run in the ordinary host, fails the job. Failures and `--checkout-daemon`
are as for an app tree ("App tree").

## Not here yet

- The whole-screen capture with `xcrun simctl io` of a probe (§7.8); an app scenario has it.
- No fuzz batch has run against the Mac yet: the tests run it against the stand-ins named below.
- Nothing here has run against the Mac: the tests run the daemon against a stand-in `ssh` that
  runs the same commands on Linux, and against the stand-ins of `oracle/OracleHost/pytests`.

## App scenario (version 1)

Request with `harness/oracle-request --kind app-scenario --app <name> [--steps <count>]`.
The job has `kind: "app-scenario"`, `app: "<name>"`, an absolute worktree,
and an empty probes array. Optional integer `steps` selects the first count
of steps (from 1 through the manifest length). Without it, all steps run.
The daemon sends the app directory's scenario,
fixtures and source tree (excluding hidden files), the pinned environment,
ProbeKit and its public class lists, and the scenario runner. The source must
already exist at `apps/<name>/src` (use `tools/clone-apps <name>`).
Where `apps/PINS.json` gives the app a `project_directory` (tools/clone-apps),
the project, and the description and generated project below, are in that
directory of `src/`; the whole `src/` is still sent, the daemon passes the
directory to the Mac runner as `--project-directory`, and `tools/app-scenario`
builds and runs it.
`--screenshots` adds the optional boolean `screenshots` field. It goes with
`--source-directory` as with `--app`, and `harness/app-recording` passes it for a request with
measurements (harness/app-recordings.md). When true, the
Mac runner captures the simulator's screen with `xcrun simctl io` once each
step's snapshot is accepted, and the daemon puts the PNG into the bucket and
its key into the step's `screenshot`:
`shots/mac/<oracle_env_sha256>/<scenario directory>/<sha256 of the inputs>/<step id>.png`.
Neither the Mac nor the result keeps the image (PROMPT.md §7.8). Without the
flag no step has `screenshot`; recordings are made without it.
For generated test apps, `--fixture` adds the optional boolean `fixture` field
to the job. When true, the request, daemon, and Mac runner use
`.build/app-scenarios/<name>` in place of `apps/<name>`. The same manifest
and source layout apply. This keeps generated inputs outside the pinned app
inventory, including when an interrupted judge leaves its fixture behind.
An item can name its own scenario directory directly with
`harness/oracle-request --kind app-scenario --source-directory Tests/OwnScenario`
(or a directory below `.build/app-scenarios/`). This sets the job field
`source_directory` in place of `app` and `fixture`. The path is worktree-relative,
with ASCII alphanumeric, underscore or hyphen components under those two roots.
The directory contains `scenario.json`, `src/` (the app source and Xcode project)
and `fixtures/` (empty for an app without network requests). The daemon rejects
symlinks and nonregular files in the transferred inputs.
The checkout-daemon option uses the same shared lock as app-tree verification.

An app that `apps/PINS.json` marks `private` (tools/clone-apps) keeps
`scenario.json`, `fixtures/` and `recorded-trees.json` in
`apps/<name>/private/`, which git ignores, and its source in
`apps/<name>/src`. The daemon adds `--private` to the Mac runner's command and
writes a successful report, as any other report is printed, to
`private/recorded-trees.json`. The result that `harness/oracle-request` prints
and `oracle/results/` keeps holds only the digests, the schema, the path of the
recording and the numbers of steps and unmatched requests. Of a failure it
names `private/oracle-error.txt`, which holds the diagnostic. A later job
removes that file first. App launch refuses a private app.

`tools/app-scenario` reads the same directory. Its report of a private app
names a step by its number from 0, the launch, and a node by its class. A
class without a documentation page and each string of the app are shown as
numbered stand-ins, equal ones alike, and logs as their line counts. Build
output, the app's output and every other diagnostic go to
`private/replay.log`, which each replay writes anew.

### XcodeGen descriptions

The `project` of a scenario may be `project.yml`. The daemon then has
`harness/xcodegen_project.py` read the description in `src/` with `nashi`'s
reader (`docs/spec/nashi/XcodeGenProject.md`) and sends beside the sources
`NashiGenerated.xcodeproj` with one configuration, `Debug`, holding the
description's debug settings (its `.xcconfig` files among them) and the
application target with its local packages, and the Info.plist the
description generates. Entitlements are left out, since the recorded app is
built unsigned. The generator has `nashi build --plan --leave-out-missing`
read the description. Nothing of it is made on the
Mac and XcodeGen runs nowhere. While the root checkout has no
`harness/xcodegen_project.py`, its daemon predates descriptions, and
`harness/oracle-request --source-directory` asks the checkout's daemon for such
a scenario, as with `--checkout-daemon`. A source path or configuration file that the
description names and `src/` lacks is left out; the report lists them in
`missing_files`. Missing files do not end the recording; a missing local
package, a path outside `src/` or a description the reader refuses does.

An app of `apps/` without a scenario records one step, its launch:
`harness/oracle-request --kind app-scenario --app <name> [--screenshots]`.
The project is the `project.yml` or single `.xcodeproj` at the root of `src/`, or
of the app's `project_directory`,
and the target its one iOS application target. After a success the daemon
writes the scenario it used to `scenario.json` (with an empty `fixtures/`) in
the worktree that asked, where no file of that name was.

A private app can have several scenarios beside each other
(harness/app-recordings.md, "Private scenarios"). With `--scenario <name>`,
`harness/oracle-request --app` and `tools/app-scenario <name of the app>` read
`scenario.json`, `fixtures/` and `recorded-trees.json` from
`apps/<name>/private/scenarios/<scenario>/`, and `oracle-error.txt` and
`replay.log` are written there. The job holds the name in `scenario`, and the
daemon passes `--scenario` to the Mac runner. A job with `scenario` records no
launch for a missing `scenario.json`. `private/xcodegen/`,
`private/missing-files.txt` and `private/xcodegen.log` stay where they are.

### Assets (version 1)

A named scenario of a private app can take files that the app's own repository
leaves out. `private/scenarios/<name>/assets.json` says which:

```json
{"version": 1, "directory": "/absolute/directory/of/this/machine", "at": "App/Assets/Extra"}
```

The content of `directory` is laid into the app's source below `at`, a path from
the top of the clone. `harness/scenario_assets.py` reads the file for every
tool, and each of these refuses the scenario:

- `directory` is not a directory (a link to one is not), or lies in the
  repository or holds it (the root checkout and its worktrees);
- `at` is not a relative path without `.`, `..`, `.git` or `.build`; a
  `.gitignore` of the clone does not ignore it (a global or `info/exclude` rule
  does not count, and the clone must be a git clone); it is in the clone, even
  empty; an entry on the way is not a directory; or one differs from it only in
  case;
- the directory holds an entry that is neither a file nor a directory (hidden
  ones too), names that differ only in case, a name that is not printable text,
  no file, a file over 128 MiB, over 512 MiB together or over 20000 entries;
- `assets.json` is beside anything but a named scenario of a private app.

Hidden files and directories are not laid in, as the daemon leaves them out of
every tree it sends. A message of a refusal gives counts and directories, never
a name of the files or of the app.

The daemon lays the files into the tree it sends and reads an XcodeGen
description from that tree. It starts the runner with `--assets`, and the runner
removes the source it was sent and `work/scenario/`, which holds the copy it
built, before it reports, however the run ended: a requester that timed out or
lost the connection leaves nothing behind once the run is over. When the daemon
has the report it removes `tree/` and `work/scenario/`; a removal that fails
fails the job. Every job's send removes `tree/` and `work/scenario/`
first, which clears what a run that was killed on the Mac left.

The recording keeps `assets_sha256`, the SHA-256 of the compact JSON
`[<at>, [[<relative path>, <SHA-256 of the file, or null for a directory>], ...]]`
in the order of the paths. A scenario without `assets.json` has no such key, and
its recordings are as before. A replay whose files, or whose lack of them, give
another value than the recording is refused before it builds.

`tools/app-scenario` copies the clone, without `.git` and `.build`, to
`.build/app-assets/<app>/<scenario>/src` of its checkout, lays the files in, and
builds and runs the copy; the clone is not changed. What the last build left in
the project's `.build` of the copy stays. Nashi has no AAC decoder
(`docs/known-gaps/AVFAudio/AVAudioPlayer.md`), so there each AAC sound, found by
its content and `ffprobe`, is rewritten by the system's `ffmpeg` as 16-bit WAV
under the same name. A file whose `ftyp` box names a picture (HEIC, HEIF, AVIF) is
no sound: it is laid in unchanged and needs neither program. This is an aid of the tests alone (PROMPT.md §2.2 item 9);
where a file may hold AAC and `ffmpeg` or `ffprobe` is not on `PATH`, the step
fails and says so. A film with an AAC track is left as it is. To run such a copy
by hand:

```
tools/app-scenario <app> --scenario <name> --lay-out
./nashi run <the source it prints> --fixtures <the fixtures it prints>
```

For the private app:

```
tools/clone-apps fizzlemo-ios
harness/oracle-request --kind app-scenario --app fizzlemo-ios --screenshots
```

A private app also keeps `private/xcodegen/` (the generated files),
`private/missing-files.txt` (one path a line) and `private/xcodegen.log` (the
reader's warnings); each job removes what an earlier one left of them. The
printed result holds only the number of files left out and the path of the
list.

A scenario, `apps/<name>/scenario.json` unless the app is private, is an object with integer
`version: 1`, the project (`project`, an Xcode project filename or
`project.yml`), its application target name (`target`), optionally
`arguments`, a list of at most 64 nonempty strings that are added to the
launch arguments, and two arrays:

- `fixtures` entries have a unique pair of HTTP `method` and absolute
  `url`, a regular `file` directly under `fixtures/`, and a
  `contentType`. An empty array permits no fixture requests. The fixture protocol supplies a 200 response containing the
  file bytes. All listed fixtures must be served at least once for a full
  run. For a prefix, all fixtures remain available and only those required
  by the selected snapshot waits must be served.
- `steps` entries have a unique `id`, an `action` (`launch` first,
  followed by `tap`, `press`, `swipe`, `type`, `rotate`, `permission` or `relaunch`), and a `wait` element query or snapshot wait.
  Tap, press, swipe and type specify an `element`, `coordinate`, or direct `point`, and type
  specifies nonempty `text`. `press` also has `duration`, a number of seconds from 0.5 to 3: the
  runner holds its finger at the place for that long (`press(forDuration:)`), and the replay runs
  `nashi tap <point> --long <duration>`. `Tests/PressMenuApp/recorded-trees.json` shows a context menu
  opened by such a step: its items are in the tree of the `menu` step, and the step after it taps one.
  `swipe` drags one finger. It begins at the place a tap would take and goes by `by`, two whole numbers
  of points `[dx, dy]`:

  ```json
  {"id": "up", "action": "swipe", "point": [0.5, 0.86], "by": [0, -300],
   "wait": {"snapshot": {"fixtures": [], "changed": false}}}
  ```

  The check refuses a way shorter than 20 points and one that leaves the window (402 by 874 points, 874 by
  402 while the device is on its side); where the start is an element's or a selector's, the runner and the
  replay fail a step that ends outside. The runner drags with
  `press(forDuration:thenDragTo:withVelocity:thenHoldForDuration:)` at 600 pixels a second (200 points)
  and rests half a second before the finger lifts, so that no content runs on and the end does not depend
  on the speed
  (<https://developer.apple.com/documentation/xcuiautomation/xcuigesturevelocity>). The replay runs
  `nashi swipe <x1>,<y1> <x2>,<y2> --duration <length / 200> --hold 0.5`, which moves a finger over the
  same way by the messages of a live client (docs/spec/NashiHost/SessionRequests.md, "Swipe").
  Launch may specify
  Boolean `reactivate` to press Home after launch, wait for the app to enter
  the background, then activate the same app before waiting for its content.
  The Countries scenario launches directly. The oracle landing run reported
  the country-list fixture served, an active scene and two visible rows
  in the in-process window snapshot, while the accessibility tree held
  only the environment controls (DECISIONS.md, ADR-0261 amendment of
  2026-12-20). Its waits therefore use snapshot structure.
  An element
  query has a `type` (`staticText`, `button`, `searchField`, `textField`, `image`, or `any`),
  and optionally either a `label` identifying the element or a `labelPrefix`
  matching the start of its accessibility label. There are at most 30 steps.
- `rotate` and `permission` may stand at any step after the launch and take
  no `element`, `coordinate` or `point`. `rotate` has `orientation`,
  `portrait` or `landscape` (the interface orientation landscape right, the
  device turned to the left). The optional boolean `windowMustFollow` makes the runner stop
  before the step's normal wait if the app's window does not reach the requested portrait or
  landscape shape within five seconds of setting the device orientation. False or absent keeps
  the normal wait. An app that needs a reliable turn can expose a button that sets the orientations
  the app answers and calls [`requestGeometryUpdate`](https://developer.apple.com/documentation/uikit/uiwindowscene/requestgeometryupdate(_:errorhandler:))
  on its window's scene. Tap the button and use a snapshot wait that matches a `UIWindow` with
  the turned width and height. `permission` has `service`, which is
  `notifications`, and `answer`, `grant` or `deny`: the step waits for the
  system's alert and taps its button once, so the app must have asked by then,
  and uninstalling the app before each run forgets the answer. The alert is in
  the device's language, so the button is taken by its place: the alert has
  two, and the first refuses. A step after which the alert is still there
  fails. Where a step fails over the alert, the diagnostic lists SpringBoard's
  alerts, buttons and texts. A `permission` step while the device is on its
  side (after `rotate` to `landscape` and before `rotate` to `portrait`) is
  refused by the scenario's check: with the device on its side a tap on the
  right button of the system's alert reached the other one. The runner holds
  the device upright before the launch and after the scenario. The replay
  runs `nashi set orientation <orientation>` and
  `nashi permission <service> <answer>` (PROMPT.md §8.1); where `nashi` lacks
  the command, the step and the replay fail. Rotation observations for private apps
  stay with the rest of the private recording.
- `relaunch` ends the app and launches it again with the data it has kept, so that a later step shows what
  the app remembers:

  ```json
  {"id": "again", "action": "relaunch", "wait": {"snapshot": {"fixtures": [], "changed": false}}}
  ```

  It takes a `wait` like that of the first launch (`changed` is false) and no other field, may not be the
  first step, and a scenario holds at most three. The runner ends the app by `XCUIApplication.terminate()`,
  waits until it is not running, and launches the same application object, so with the same arguments and
  environment; nothing is installed or erased. The replay ends the app's process (SIGTERM, then SIGKILL
  after two seconds) and starts it by `nashi run` in the same working directory with the same fixtures and
  arguments, which keeps the app's data container. Commands, log lines and the end of the replay then go by
  the new process. It fails a step whose app had ended before, does not end, or ends while it starts again.
  With `logPrefix`, a step's lines are those since the first launch, over all processes. The device keeps
  its orientation and the app its answers to permission alerts. A new session's device starts upright, so
  where the last `rotate` step before the relaunch left the device in landscape, the replay turns the new
  session after its launch, whatever shape the recorded window has. A `rotate` step turns the session as it
  says, before and after a relaunch.
  A wait's `fixtures` after a relaunch count what the new process was served; the run as a whole still
  requires each fixture to have been served to one of them.
  `Tests/RelaunchApp` is an example.
- A snapshot wait is `{"snapshot": {"fixtures": [0], "changed": false}}`.
  `fixtures` contains unique zero-based indices of responses that must have
  been served before sampling. `changed` requires a structure different from
  the previous step's final capture and must be false for launch and relaunch. Four
  consecutive matching captures, separated by half a second, must have the
  same class, rounded root-frame geometry, visibility, alpha (rounded to
  hundredths) and child order. Optional `match` is an array of geometry
  selectors, at least one of which must find a visible view at each capture.
  Text and accessibility data do not participate in these waits.
- A direct `point` is `[x, y]` in normalized window coordinates, with each
  finite fraction in `[0, 1)`. An optional element query takes precedence.
  A direct point and a geometry selector cannot appear in the same step.
- A `coordinate` target is an array of geometry selectors tried in order.
  If an element query is supplied, a hittable element takes precedence.
  Each selector has inclusive `width` and `height` ranges in points and a
  `region` of `[minX, minY, maxX, maxY]` in normalized window coordinates.
  It matches a visible view whose `rootFrame` size and center satisfy those
  ranges. An optional `classes` array restricts the recorded class names.
  `order` defaults to `top` (topmost center, then leftmost, then largest
  area). `front` searches in reverse snapshot traversal order, for a
  presentation in front of the underlying content. `point` optionally gives
  a normalized position within the matched frame, defaulting to its center.
  There are at most eight selectors in an array, at most sixteen class names
  per selector, and sizes range from zero to 10,000 points. Region and point
  fractions range from zero to one.
  The position must be within the window. The test converts it to an
  XCUI coordinate and performs a real tap, followed by typing for `type`.
  The Countries selectors use the sorted list and view sizes in the pinned
  app's CountriesList, CountryCell, CountryDetails and ModalFlagView sources.
  The launch observation in `docs/first-app-trees.md` includes a bottom
  view of 336 by 38 points with a search-icon-sized image and label-sized
  sibling. A geometry selector prefers this region and taps toward its left.
  The search action tries class matches at both edges before geometry-only candidates, bottom first in each group.
  The bottom placement is a candidate suggested by the review's cited Apple
  WWDC25 session 323 (<https://developer.apple.com/videos/play/wwdc2025/323/>).
  The live search tap at (117, 822) opened the keyboard, but XCUITest
  application typing failed because its accessibility hierarchy had no focused
  descendant. For coordinate-based letter input the runner taps visible
  keyboard keys, including shift when needed, through XCUITest.
  The exact later-step geometry still requires the live judge.

- An optional nonempty string `logPrefix` selects app-owned lines written to
  standard output. The app should write complete UTF-8 lines and flush them
  before the step settles (for example, use `print` followed by `fflush(nil)`).
  Each captured step records all complete lines starting with that prefix since
  launch, in order and without the newline. This allows assertions about which
  view handled input even when the view tree does not change. The prefix excludes
  unrelated process output. Existing scenarios without the field retain the
  tree-only recording format.

The Mac runner copies the app source to its work directory, adds a UI-testing
target and test-only recording and fixture sources to the copied Xcode project,
and invokes xcodebuild test on the pinned simulator. The original app sources
are unchanged. The test uses XCUIApplication for interaction and requests
an in-process ProbeKit snapshot after the wait element appears and animations
settle, or samples until the snapshot wait succeeds. The exchange directory
holds sequential sample requests (`sample-request-N`), scene state
(`sample-scene-N.txt`) and atomic capture documents (`sample-tree-N.json`).
The test publishes the most recent sample and scene state for each step as
`tree-I.json` and `scene-state-I.txt`, including on failure. See Apple's public
documentation for the API
entry points:
<https://developer.apple.com/documentation/xctest/xcuiapplication>,
<https://developer.apple.com/documentation/xctest/xcuicoordinate>,
<https://developer.apple.com/documentation/foundation/urlprotocol>,
<https://developer.apple.com/documentation/foundation/urlsessionconfiguration/protocolclasses>.

Fixture interception is installed before app startup by supplying a URLProtocol
to default and ephemeral URLSession configurations and at URLSession creation.
The UI-controlled app process clears the unit-test-host environment marker so that
apps with a unit-test-only entry point can launch normally. The registered protocol
claims all HTTP and HTTPS requests, answers an unmatched request with a URL
loading error, and records its method and URL in the exchange directory. This path is intended for apps using these URLSession configurations;
background sessions, raw sockets and WebKit networking require separate
interception before a scenario using them can run with the same guarantee.
The pinned Countries app uses a default URLSession configuration in
AppEnvironment.swift and shares that session across its web repositories.

A successful result contains `result: 1`, `ok: true`, `exit: 0`,
the ProbeKit `schema`, `scenario_sha256`, `oracle_env_sha256`, and
`steps: [{"id": "...", "tree": {...}}, ...]`, in scenario order, and
`unmatched_requests`, an array of objects with `method` and `url`. For a scenario
with `logPrefix`, each step also contains a `logs` array of strings.

New recordings include a `rotation` object on every `rotate` step. `deviceOrientation` is
the value read back from the device immediately after setting it (`portrait`, `portraitUpsideDown`,
`landscapeLeft`, `landscapeRight`, `faceUp`, `faceDown`, or `unknown`). `windowBefore` and
`windowAfter` are the sampled app window's bounds as `[width, height]` in points, or null if
unavailable. `changedAfterSeconds` is the time of the first observed size change, measured
from setting the device, or null if none was observed in five seconds. The Linux replay accepts
older recordings without this object for steps that do not require the window to follow. It
continues to set the requested orientation and compare the snapshot as before.

If the required window turn fails, the result has `failure: "windowDidNotTurn"` and the
same `rotation` object. The diagnostic names the window size and the app-button alternative.
For a private app, the public failure only gives the category and the path to its diagnostic.

The launch step and each relaunch step, and no other, also holds the boolean `waitHeldAtFirstReading`:
whether its wait condition held at the runner's first reading, taken once
`XCUIApplication.launch()` has returned (after the reactivation, when the step
asks for one; after a relaunch, of the new process). For a snapshot wait the first reading is the first snapshot, and
the condition is that the step's fixtures were served and its `match` found a
view; the four stable captures are not part of it. For an element wait it is
whether the element exists then. The daemon and the Linux replay refuse a
result without it, so a recording made before the field was added is refused
and must be made again. The app
recorder captures its standard output alongside each snapshot and publishes the
log from the accepted sample. The daemon
checks the original manifest digest, selected step sequence and snapshot nodes. Failures have
`ok: false`, an exit status from the app-tree table and a diagnostic. Where the
test failed, the diagnostic begins with the failed step and the labels of the last
tree the app showed (harness/app-recordings.md, "Step report"). For a failed
scenario step following input the tapped screen
point and the views whose root frames contained it in the pre-tap in-process
snapshot, including hidden and overlapping views, comes next. The XCUITest app state, unmatched
requests, app standard error and newly created app or test crash reports follow.
The failed wait's in-process snapshot, if any, and Xcode's diagnostic come last.
A failed action-element or post-action wait requests the same ProbeKit
capture as a successful step, without requiring an accessibility element.
If the snapshot wait itself expires, the test retries in diagnostic mode.
Scene state is recorded separately for each step before writing its snapshot,
so a capture that completes at the timeout boundary also has its scene state.
The diagnostic records scene activation states and whether a key window
exists, then lists the snapshot's views in tree order with class, frame, root frame,
hidden flag, alpha and recorded text. If no key window exists, the failure
capture uses an available scene window. If no window can be captured,
the diagnostic states that explicitly. Only the Xcode output is shortened, after
its lines whose only error is `(null)` are left out.
The live judge prints the decoded failure diagnostic in full, and
`tools/check` retains it using the rules in `harness/check-signature.md`.
No probe goldens are written. The landing judge runs
`python3 harness/tests/test_oracle_app_scenario.py --live` to validate the
full six-step scenario and requires the committed inventory to cover all six
steps. After the Linux build succeeds, the same live judge
also creates an own-source minimal UIKit app, records its launch through XCUITest,
and gives the exact response to `tools/app-scenario --steps 0 --fixture`. It also
runs a named own-source scenario through launch, direct point tap, element tap,
and direct point text entry. It requires one `Scenario: hit` line after each
of the two taps, followed by one `Scenario: typed ` line per character of `abc`.
The app's byte bars must also decode to that text. The judge compares the
complete oracle recording against the Linux replay of that source. The live
scenario runs in its own phase after the other build-dependent checks. Its temporary
app and recording are removed when the judge ends. The ordinary test mode checks the fixture
and scenario format without a Mac. The text-input fixture is retained for UIKit/TextInput.

The live judge retains its successful response at
`.build/oracle-app-scenario-recorded-trees.json` in the item worktree.
The first app's recorded successful scenario response is kept at
`apps/clean-architecture-swiftui/recorded-trees.json`. To regenerate the
inventory after recording a new prefix or the full scenario, run

```
python3 harness/first_app_trees.py apps/clean-architecture-swiftui/recorded-trees.json > docs/first-app-trees.md
```

The renderer uses the recorded class markers and child order directly, per
the view snapshot contract in `conformance/ProbeKit/README.md`. It reports
counts and root-relative frames for each recorded step, including private
nodes and their descendants. The judge checks the committed inventory
against its recorded input. A fresh live run establishes that launch still
succeeds; the committed recording describes the observation from which the
inventory was generated.

### Linux replay

`tools/app-scenario <name> [--steps <n>]` consumes a successful version 1
app-scenario response saved verbatim as `apps/<name>/recorded-trees.json`.
For the first app, this is the committed response described above. The recording
may cover a prefix of the manifest. With `--fixture`, the replay instead uses
`.build/app-scenarios/<name>/recorded-trees.json` and the source and fixtures in
that directory. With `--source-directory Tests/OwnScenario`, the replay uses
`recorded-trees.json`, `src/`, and `fixtures/` from that named directory, just as
the oracle request does.
Replay validates the manifest and pinned environment digests and requires the
selected step IDs in order. The replay count excludes launch, so `--steps 0`
requires a recording of launch (oracle `--steps 1`), and omitting the option
requires a complete recording. A missing or stale recording is an error.

The runner uses `nashi build` on `apps/<name>/src`, then `nashi run` with the
scenario fixtures in a fresh session and data container. The launch passes
`-AppleLocale` and `-AppleLanguages` arguments and `TZ` from the pinned
oracle environment, using the same language derivation as the Mac runner.

The runner of a recording is an accessibility client, and the replay brings the
session's client in the order the recording shows. Its readings are
`nashi tree --no-client`, which do not count as the client, and it brings the
client once for each process, by `nashi tree --bring-client`: if `waitHeldAtFirstReading` of the
step that launched it is true, with the first reading at which the step's wait condition
holds (match, or element exists), and otherwise with the replay's own first
reading. The reading the client comes with is answered with the screen before
it, so it is not one of the four stable captures. No delay and no scenario field
decides this.

It uses the previous
Linux snapshot to select a point for `nashi tap` and sends text with `nashi type`.
The geometry selectors follow the rules above. Element matching uses recorded
public view classes and accessibility labels. Where no view matches, it takes the
first element with that label and the trait of its type that a visible view is or lists
(`accessibilityElements` of the snapshot), as SwiftUI publishes a control without
a public view of its own. Geometry is the fallback.
Snapshot waits use the same four stable captures and structure conditions. A
step that has not had them after 30 seconds fails at the first capture that
differs from the one before or does not meet the wait, so slow captures of a
screen at rest do not fail it;
fixture request completion is not yet observable through the Linux CLI.
Each captured tree is compared by the shared snapshot comparator in
`tools/comparator/compare.py` at the default three-times screen scale. Every
difference the comparator collected (it stops collecting at `MAX_DIFFS`) is
printed for a failing step, one `<step>: FAIL: <difference>` line each. A step
with no difference whose wait did not settle prints that instead. When the class
sequences of two child lists differ, that is one difference, and the leading
children whose classes agree are still compared. For a `logPrefix` scenario,
the replay reads the session output log after each settled capture and compares
the complete selected lines exactly against that step's recorded `logs` array.
Failures to build, launch,
interact, settle, or compare cause a nonzero exit. Launch reactivation requires
a future CLI operation. The CLI delivers point taps to UIKit and text to an explicit NashiHost input provider.
UIKit text requests fail until UIKit/TextInput provides focus and key input.

## Standalone app launch log (version 1)

An item flow can request
`harness/oracle-request --kind app-launch --app-source <directory>`.
Use `--checkout-daemon` when verifying a new daemon implementation under
the existing shared oracle lock. The job contains `kind: "app-launch"`,
`source_dir` (a worktree-relative directory under `apps/`, `Tests/`,
`harness/tests/` or `.build/app-launch/`), the absolute worktree and
an empty probes array. The directory contains one Xcode project with an
application target named after the project. For Linux replay it also needs
the ordinary inputs of `nashi build`. The daemon snapshots the source
tree, excluding hidden entries, rejects links and other nonregular
entries and case-colliding names, and sends the same bytes it hashes.
The Mac checks the pinned environment, builds with Xcode for the simulator
and installs and launches the app as its own process, using the pinned
locale and timezone. The app is removed after capture.

The app writes its own records as UTF-8 lines to standard output, with
the prefix `NASHI_LAUNCH: ` followed by the value. It must flush each
line when written (for example, the live fixture calls Swift's `print`
and flushes standard output with `fflush(nil)`).
It writes a complete line `NASHI_LAUNCH_ACTIVE` after its activation
callback has logged the last desired record. The runner attaches the
simctl launch console at launch, reads complete marked lines in order
through the first complete active marker, and terminates the process.
Unmarked console diagnostics and subsequent records do not enter the
golden. A missing marker within 30 seconds fails the request. The live
fixture checks that both a top-level entry record and a will-finish
callback observing no key window arrive before the active record.
The landing oracle response for job 001797831554192-2946e367 recorded
`main`, `will key window false`, and `active`, demonstrating capture
from the fixture's first entry-point log through activation. The live
judge repeats this check for the current source digest.

A successful result is a JSON object with integer `result: 1`,
`exit: 0`, Boolean `ok: true`, `source_sha256`,
`oracle_env_sha256` and `lines` (ordered strings without the prefix).
The source digest hashes the UTF-8 bytes of Python's
`json.dumps(sorted(files.items()), ensure_ascii=True)`, where files maps
each source-directory-relative POSIX path to the SHA-256 of its bytes.
Failures use the app-tree exit statuses and contain an error diagnostic.
The request's response may be saved verbatim as a launch golden outside
the source directory. The replay command
`tools/app-launch-log <directory> <golden.json>` validates both hashes,
builds and runs the same source with Nashi in a fresh session and checks
exact record order and values through the same marker. Missing or stale
goldens fail before build. The live judge retains its oracle response at
`.build/app-launch/recorded-launch.json` before validating it, and retains
raw target console output at `.build/app-launch/target.log` (empty if
no target process was launched). The replay command accepts `--target-log`
to select the latter file and reports both paths with the first differing
record. A nonzero build prints the build command's output. A nonzero simctl
launch console exit includes the tail of `console.log` in the response.
The live judge retries only console-exit failures, up to three requests in
total, retaining each failure as `failed-launch-<attempt>.json` alongside
the final response.
