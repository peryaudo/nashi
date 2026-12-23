<!-- SPDX-License-Identifier: Apache-2.0 -->
# The differential fuzzers

A fuzzer (PROMPT.md §7.7) has a generator, which makes cases from seeds on Linux, and an
interpreter, a probe built on both sides that reads cases at run time and records what each
does. This directory holds what every module's fuzzer shares: the run of a batch on both sides,
the comparison, the fuzz run over a range of seeds, the minimizer, and the Linux side with the
regression cases. A module adds `fuzz/<Module>/Generator.swift`, `Interpreter.swift`, `check.py`,
a `run` that names the module, and a `README.md` that states its operations.

This file is the one statement of what these parts share with each other and with the oracle
(`.claude/agents/nashi-implementer.md` R51). Each convention has a number that rises with every
incompatible change.

| Convention | Sections | Version |
|---|---|---|
| Batch and records | "Batch", "Input", "Records" | `fuzz` 1 |
| Regression case | "Regression case" | `regression` 1 |

What is stated elsewhere: the fuzz batch of the oracle's run job and its result in
`oracle/README.md` ("Fuzz batches"); `oracle/run.sh --input` in `oracle/OracleHost/README.md`
("Input"); the result document and the comparison rules in `tools/comparator/README.md`; the
Linux probe runner in `conformance/ProbeKit/Linux/README.md`.

## Files

| File | What it is |
|---|---|
| `fuzzlib.py` | batches, records, comparison, the two sides, the fuzz run, the minimizer |
| `fuzzlinux.py` | the Linux side, for `tools/conform`: the fuzzer built as probes of the stage, the regression cases, the self-check |
| `minimize` | the minimizer's command |
| `tests/test_fuzz.py` | tests of all of it against stand-ins; run by `tools/conform --ratchet` before the self-checks, and so by `make check` in a full run |
| `tests/test_coregraphics.py` | a difference planted in a CoreGraphics path sequence is found and minimized; run with `test_fuzz.py` |
| `tests/test_coretext.py` | the 0.5 point of a width or height in CoreText's cases; run with `test_fuzz.py` |
| `../<Module>/run` | the fuzz run of one module |
| `../<Module>/check.py` | the self-check of one module's fuzzer ("Self-check") |

## Batch

```json
{"fuzz": 1, "module": "Combine", "cases": [{"id": "s17", "ops": [{"op": "send", "value": 3}]}]}
```

An `id` is 1 to 80 letters, digits, `_`, `.`, and `-`, not starting with `.` or `-`, and no two
cases of a batch have one. `ops` is the operation sequence: objects that each name an `op`; what
the operations are is the module's (`fuzz/<Module>/README.md`). A case may carry other members
(the generator adds `seed` and `class`), which the interpreter does not read. Every sequence of
operations of a module is a case its interpreter can run, in any order and with any left out:
that is what lets the minimizer cut a sequence anywhere.

A generated case has the id `s<seed>` and depends on its seed alone.

## Input

Both hosts hand the batch to the probe at run time: the environment variable `NASHI_PROBE_INPUT`
names a file that holds it. Nothing is built for a case. The generator is handed
`{"fuzz": 1, "module": "<Module>", "generate": {"start": <seed>, "count": <cases>}}` the same way,
on Linux only.

A probe that cannot use its input (no variable, a file it cannot read, a format or an operation
it does not know) ends the host after printing a line that holds `NashiFuzz: unusable input`.
That is a failure of the fuzzer and never the outcome of a case.

## Records

The interpreter writes an ordinary result document. Its first record is the header, key `fuzz`,
an object. Then, for each case in the batch's order, it prints the line `NashiFuzz: case <id>` on
standard error and, when the case has run, records under the key `case <id>` what the case did.
The generator records the header and, under `case s<seed>`, each case it made.

A host that ends while the interpreter runs ended in the case of the last such line: that case
has the outcome `crash`, `timeout`, or on Linux `trap`, and the host is launched again with the
batch less that case, so a case that ends the host takes no other case with it.

## Outcomes and findings

The outcome of a case on one side is `{"status": "ok", "record": {"kind", "value"}}`, or
`{"status": "crash" | "timeout" | "trap", "detail"}` (`trap` on Linux only, with `trap`, the API),
or in the simulator `{"status": "unstable", "detail"}` when three runs did not record the same.

The oracle isolates up to 100 cases that end the simulator's host (`oracle/OracleHost/README.md`,
"Input"). A batch that is `crash` or `timeout` as a whole is halved, down to single cases, only
when the last line `NashiFuzz: case <id>` of its `detail` names a case of the batch: more cases
ended the host than one run isolates. When the `detail` holds `NashiFuzz: unusable input`, or its
last such line names no case of the batch, the host ended outside every case, and the run fails
(status 4) with no outcome for any case. A batch that is `quarantined` as a whole is halved
until the case whose runs disagree stands alone, which is `unstable`.

A finding compares the two: `same`; `diff`, when the records differ by the rules of PROMPT.md
§7.3 (`tools/comparator/compare.py`; in the cases of CoreText, whose records are text measurements with
the test fonts, a number under `width`, `height` or `size` may differ by 0.5 point) or the case ended the host on Linux only; `simulator_crash`,
when the case ended the simulator's host, whatever Linux did: there is nothing to compare with,
and the input goes to the generator's exclusion rules (§7.7); `unstable`.

## Commands

```
fuzz/<Module>/run --seeds <first> <last> [--batch <cases>] [--work <dir>]
```

Runs the seeds first to last, both included. Seeds range from 0 to 2^62. The default batch
size is 1000 cases (`--batch` for fewer).
Each batch is generated and run on Linux by `tools/conform --fuzz <Module> --seeds`, written to
`fuzz/<Module>/batches/<name>.json`, run in the simulator by `harness/oracle-request` with that
path, and compared. If the document the Linux host writes or the result file made of it exceeds
16 MiB, the range of seeds is halved and each half is run on both sides in order, recursively if needed. A single seed whose Linux result
still exceeds the limit fails the run (status 4) with the seed named in the diagnostic. The
findings of the parts are kept together under the original batch, and later batches begin with
ranges smaller than the one that was too large. Batches overlap: while the simulator has some, the
next ones run on Linux, one at a time. They are recorded in the order of their seeds, so the result
is that of one batch after another. It prints a summary:

```json
{"module": "Combine", "seeds": [0, 9999], "cases": 10000, "same": 9998, "diffs": 1,
 "diff_files": [".build/fuzz/Combine/seeds-0-9999/diffs/s17.json"],
 "simulator_crashes": [{"id": "s4", "status": "crash", "case": {}, "detail": "..."}], "unstable": [],
 "oracle_reachable": true, "interpreter_sha256": "...", "oracle_env_sha256": "..."}
```

Each diff path ends in `s<seed>.json`, in ascending seed order. A fuzz item reruns
the same command over the whole range after its regression cases pass, until
the report has zero diffs. See [the item result contract](../../harness/item-result.md).

A diff file is `{"fuzz": 1, "module", "case", "mac", "linux", "differences", "interpreter_sha256",
"oracle_env_sha256"}`. The work directory (default `.build/fuzz/<Module>/seeds-<first>-<last>`)
keeps one record for each batch judged, so a run that was stopped goes on where it was: a batch
judged on the same tree (the files of the commit but `docs/` and the notes at the root, what differs from it, and what git does not track, below the
sources, ProbeKit, the fuzzers, `tools`, and `oracle`) is not run again, and one judged on another
tree is, after its diff files are removed. The repair flow sets
`NASHI_FUZZ_RECHECK_DIFFS=1` on reruns to judge batches with recorded diffs anew
even on the same tree. Clean batches on that tree are still reused. A run takes
long: start it with `harness/long-run`.

```
fuzz/minimize/minimize --module <Module> [--work <dir>] <diff file>...
```

Runs the cases of the diff files again as they are, then minimizes those that still differ by
delta debugging of the operation sequence (ddmin: the sequence in parts, then without each part,
with smaller parts whenever none of those still differs, until no single operation can be left
out), all cases together, one batch on both sides for each round. Writes
`conformance/regressions/<Module>/<case id>.json` for each. If that name is already occupied by
a different assertion, it tries the original id followed by `.2`, `.3`, and so on, keeping every
previous case. The same origin, operations and expected record under an existing candidate name reuse
that file without changing it. Suffixed ids use the regression filename and `case.id`, while
`origin.id` retains the original id. Regression ids may be up to 80 characters (origin ids up to
60). It prints `{"module", "regressions": [paths], "not_differing": [case ids]}`. A candidate
that ends the simulator's host does not count as differing. In the work directory (default
`.build/fuzz/<Module>/minimize`) it writes `input-round-<n>.json` and `linux-round-<n>.json`,
removes those an earlier run left, and touches nothing else, so the directory may be the one of
a fuzz run; a `--work` that is there and is no directory, or that holds a directory under the
name of such a file, is refused (status 2).

| Exit status | `run` | `minimize` |
|---|---|---|
| 0 | every case is the same on both sides, or ended the simulator's host | done |
| 1 | at least one case differs | |
| 2 | the command line or a file given cannot be used | the same |
| 4 | a side failed (the build, a host outside every case, the oracle's run): no verdict | the same |
| 6 | the oracle gave no result in time; the batch stays queued with its file, and the same command later goes on from it | the same |

## The Linux side

`tools/conform --fuzz <Module> (--seeds <start> <count> | --input <batch file>) [--output <file>]`
is the one way a batch runs on Linux. The Linux probe runner builds
`fuzz/<Module>/Interpreter.swift`, and `Generator.swift` when it is there, as the probes
`<Module>/Fuzz/Interpreter` and `<Module>/Fuzz/Generator` of a stage that holds no probe of the
tree, under the runner's lock and after its self-check, and keeps what it keeps of such a run below
`.build/conform/fuzz/<Module>/`. So the functions are `probe_<Module>_Fuzz_Interpreter` and
`probe_<Module>_Fuzz_Generator`. Foundation and CoreGraphics stage on the Nashi target for Objective-C
interop. Combine stages on the toolchain build. The command prints:

```json
{"fuzz": 1, "module": "Combine", "source_sha256": "<of Interpreter.swift>", "batch": {}, "cases": {"s17": {"status": "ok", "record": {}}}}
```

Exit statuses: 0 the batch ran, whatever its cases did; 2 the request cannot be used; 3 and 6 as
for any run of the probe runner, and 3 also when the interpreter or the generator does not
compile, refuses its input, records other cases than it was given, or ends the host outside
every case.

## Regression case

`conformance/regressions/<Module>/<case id>.json`, written by the minimizer and by nothing else:

```json
{"regression": 1, "module": "Combine", "case": {"id": "s17", "ops": []},
 "expected": {"kind": "value", "value": []},
 "linux": {"status": "ok", "record": {}}, "differences": ["..."],
 "origin": {"id": "s17", "seed": 17, "class": "valid"}, "origin_ops": 9,
 "interpreter_sha256": "...", "oracle_env_sha256": "..."}
```

`case` is the minimized case and `expected` what the simulator recorded for it; the rest says
where it came from and what Linux recorded then. `make conform` always runs them (§7.7): a plain
`tools/conform` that built and ran probes of the tree then runs the cases of every module, or of
the filter's module, through that module's interpreter and compares each record with `expected`.
A case that differs is printed as `FAIL regression <Module>/<case id>` and makes the exit status 1.
An entry below `conformance/regressions` that is not such a file in the directory of a module
that has an interpreter (a link, another suffix, a name that is no case id, another format) ends
the run with status 2: a case that dropped out would never be run.

`tools/conform --ratchet` and `--gate` do not run the regression cases: no record says which of
them have passed, so they could only require all of them, and a case stays in the tree while the
defect it shows is being fixed.

## Self-check

No oracle judges a generator or an interpreter. `tools/conform --fuzz <Module> --check`, which
`tools/conform --ratchet` runs for every module with a `fuzz/<Module>/check.py` after the tests of
this directory (and so `make check` does in a full run; not with `--modules`, the run for a change
that reaches no judge, and not in a test of the judges, which builds nothing), builds the fuzzer once and carries out `TASKS` of that file in order:
`{"seeds": (start, count)}` generates and runs those cases, `{"batch": {...}}` runs a batch, and
with `"refused": True` the batch is one the interpreter must refuse. `verify(answers)` gets, for
each task, the batch and the outcomes by case id (for a refused batch `{"refused": <message>}`,
or `None` when it ran), and returns what is wrong, one line each.

## Not here yet

- Nothing here has run against the Mac: the tests run the oracle's side against stand-ins, and
  the real interpreter has been built and run on Linux only. A wrong guess about the simulator
  shows as `build_error` or as a failed run with the tool's own message, never as a finding.
- The regression cases have no ratchet (above).
- A batch that the oracle left queued (status 6) keeps its file under `fuzz/<Module>/batches/`,
  which git ignores; nothing removes the file of a batch whose run is never asked for again.
