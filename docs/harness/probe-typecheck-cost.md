<!-- SPDX-License-Identifier: Apache-2.0 -->
# Cost of the type-check after a failed probe build

## Production stage, 2026-12-19

A public `tools/conform --filter UIKit --no-write` run, using the ordinary Linux
Swift 6.4.3 frontend, produced a failed host stage in slot 2. There were 1,293
public UIKit probes belonging to the toolchain build, seven runner self-probes,
and the stage's three other sources (`Stage.swift`, `RegisteredProbes.swift`,
`Staged.swift`), 1,303 sources in all. The runner staged and generated everything
itself. The target runner occupied the other slot at the beginning, as in an
ordinary run of this filter. `tools/build` built the host in its slot with
`swift build --product ProbeHost --jobs 32`. Its frontend job failed with the
source diagnostic `no such module 'UIKit'`. All 1,293 public sources imported
UIKit unconditionally. The runner's `blame_importers` added the other 1,292
probes to the build's error list.

The measurement was installed on `Runner.type_check` and `Runner.tools_at_once`
for this public run only. It retained the stage in place between the two
invocations of `type_check`, let that method obtain the actual failed frontend
job from the build log and construct the commands, and added `/usr/bin/time`
to report CPU, elapsed time and peak resident memory. The measurement stopped
before the next build changed the stage. The runner's usual cleanup then
removed the stage and released the slot. The numeric records and frontend
statistics are kept under `.build/typecheck-cost/production/` in the item
worktree. No generated registration source or probe was edited.

The production share count was chosen by `frontends`, with its usual CPU,
free-memory and occupied-slot inputs. The original uninstrumented frontend
pass (apart from `time`) ran five concurrent frontends. The second invocation
added `-stats-output-dir`, `-trace-stats-events` and
`-debug-time-expression-type-checking` to every command. By then the target
part had completed and there was more free memory, so `frontends` chose 14.
Each pass type-checked every source as a primary exactly once. All frontends
returned status 1. The two invocations used the same stage and the same real
failed job's search paths and options. The profile's different share count
also changed the repetition of the raw diagnostic (each frontend reports the
fatal import), so its raw diagnostic dictionary is not used as the equality
comparison.

| Pass | Frontends | CPU seconds | Elapsed seconds | CPU seconds per source |
| --- | ---: | ---: | ---: | ---: |
| Original type-check | 5 | 1,233.32 | 283.41 | 0.947 |
| Instrumented type-check | 14 | 1,715.69 | 169.74 | 1.317 |

CPU time is the sum of user and system times of all frontends, as measured by
`time`. The five original frontends individually used 229.82–269.78 CPU seconds
and reached 1.9–2.5 GiB peak resident memory. In the instrumented pass the
frontend's own user-time counters locate the cost as follows. Timers nest and
must not be added to each other.

| Frontend timer | Summed user seconds |
| --- | ---: |
| `perform-sema` | 1,691.382 |
| `Type checking and Semantic analysis` | 1,690.464 |
| `typecheck-stmt` | 1,687.639 |
| `typecheck-decl` | 1,453.584 |
| `typecheck-expr` | 271.753 |
| `parse-and-resolve-imports` | 2.161 |
| `Import resolution` | 2.041 |

The traces recorded 1,303 import resolution events in **every** frontend
(18,242 in all), but only 1,303 semantic-analysis events in total. The shares
repeat import resolution, which is less than 0.2% of the measured CPU cost;
repartitioning them would not remove the expensive semantic analysis.

Every source has expression timing entries. Summing the reported expression
wall times by source gives a median of 3.89 ms, a maximum of 24.34 s, 218
sources at or above one second, 214 at or above two seconds, and 202 at or
above five seconds. The top five sources account for 5.86% of the timing sum.
These are nested wall timings, not per-file CPU measurements. Independently,
outermost `typecheck-decl` trace durations cover all 1,303 files, have a median
of 4.07 ms and maximum of 15.05 s, and the top five account for 4.83% of those
durations. The cost is concentrated in hundreds of files rather than a few
outliers or spread evenly across all files. The expression timing sum of the
registration table is 346 ms, of `Stage.swift` 0.21 ms, and of `Staged.swift`
0.54 ms. The large generated table is not the source of the expense.

The earlier flat public-source experiment on 1,200 Combine probes found
57.06 CPU seconds over 32 shares, or 0.0475 seconds per source; those sources
mostly import available modules. The actual failing UIKit stage is about 20
times as expensive without instrumentation and 28 times as expensive with
instrumentation. It spends almost all its CPU in semantic analysis despite
the fatal missing import. The historical 2–5 CPU seconds per file is not the
mean on this particular stage and machine, but the real invocation now
exhibits the expensive recovery work that the flat sample missed. It is
especially visible in the tail of the per-source timings. The stats do not
attribute the cost to a repeated parse or import lookup, and the data do not
establish that the historical measurement used the same stage or concurrency.

## Removing the work after a fatal import

The Swift frontend's `-resolve-imports` action, described by its own `-help`,
parses and resolves imports in the supplied sources without performing
semantic analysis of bodies. `-show-diagnostics-after-fatal`, described in
`-help-hidden`, enables diagnostics otherwise suppressed after a fatal error.
On Swift 6.4.3 a fixture with an unresolved import, an invalid redeclaration,
and a missing function in another file reports just `no such module` with
`-typecheck`. Adding `-show-diagnostics-after-fatal` exposes the redeclaration
and missing-function errors as well. `-resolve-imports` with the original
flags reports the same fatal import as `-typecheck`. The frontend has been
continuing the expensive analysis to no diagnostic effect.

The runner now tries import resolution first when a failed ordinary-toolchain
build reported a missing module. It uses the exact original frontend commands
and primary shares, changing only the frontend action. It accepts the answers
only when every frontend exits with status 1 and has exactly one source
error for a missing module. A different answer, an ended
frontend, or a job with `-show-diagnostics-after-fatal` uses the full type-check
path. The same placement, diagnostic order, duplicate diagnostics between
shares, build-diagnostic precedence and importer inference remain in use.
Jobs that did not report a missing module use the existing path directly.

## Before and after on the same runner-written stage

A second normal public UIKit run held its failed host stage in slot 2 while
comparing the new and old paths. Both used five concurrent frontends, the
production count observed in the first baseline. The new path was invoked
first and the old path was invoked on exactly the same stage, failed job and
share partition with the preflight disabled. This time neither invocation
carried the statistics flags; `/usr/bin/time` measured each command. The runner
kept raw diagnostic dictionaries in memory for comparison, then applied the
usual build-diagnostic precedence and importer inference to both. The numeric
records are in `.build/typecheck-cost/production-compare/`.

| Action | Frontends | CPU seconds | Elapsed seconds |
| --- | ---: | ---: | ---: |
| `-typecheck` | 5 | 1,273.60 | 293.67 |
| `-resolve-imports` | 5 | 1.05 | 0.265 |

Every frontend in both passes returned status 1. The comparison printed
`exact raw diagnostics True` and `exact verdict and details True`; both passes
named the same one probe with the same five diagnostic repetitions, and after
build-diagnostic precedence and importer inference both excluded the same
1,293 probes with identical details. The new frontend path used 99.92% less CPU
and about 128–130 MiB peak resident memory per frontend. The measurement stopped
before subsequent builds because the two paths had already been compared on
exactly the same failing stage. The real source-stage comparison and the fixture
below exercise different types of errors.

## Equivalence fixtures

`test_import_resolution_preserves_real_frontend_verdicts_and_diagnostics` in
`conformance/ProbeKit/Linux/test_settles.py` runs the real compiler on a
stage with two probes importing a missing module, another with a semantic
error and a survivor. The old and new paths are driven through `Runner.type_check`.
It asserts all the raw diagnostics including repetitions between the original
shares, the combined build and type-check results, the next build's diagnosis
of the semantic error after the two importing probes are removed, and the
successful build of the survivor. It also asserts the full path is used if
post-fatal diagnostics were requested, another real syntax diagnostic precedes
the missing import, or the import-resolution preflight fails to give the
required answer.

The earlier fixture `test_merging_real_frontend_shares_can_change_probe_verdicts`
shows why merging the shares themselves is unsafe. A declaration collision is
diagnosed for both primary declarations in separate shares, but for only one
when they are merged. Removing that probe then lets the other compile. The
new path retains each original share. It also retains the entire source list,
so a declaration in one probe can still affect another. Exclusions from another
worktree do not establish the diagnostics of this build; the runner need not
trust them to obtain the measured saving.
