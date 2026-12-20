<!-- SPDX-License-Identifier: Apache-2.0 -->
# Cost of the type-check after a failed probe build

## Measurement, 2026-12-19

The failing stage is kept in the item worktree at `.build/typecheck-cost/stage/`.
It contains 1,200 unmodified public CoreGraphics source files (every fourth path
in the sorted list of the 4,800 Swift files under `conformance/probes/CoreGraphics/`).
The files were copied with unique names into a single module. We used Swift 6.4.3,
the Nashi frontend and the target, search paths, resource directory, module cache,
plugin path, and ProbeKit include path of the worktree's built Nashi target. The
experiment isolates what `Runner.type_check` does with file lists and primary
file lists. A `-c` frontend invocation with 38 primary files and an output for
each failed with status 1 and a source diagnostic for `import CoreFoundation`.
The frontend is then run with `-typecheck`, retaining all 1,200 inputs and the
same common flags (`-swift-version 6 -module-name ProbeStage -parse-as-library
-Onone -diagnostic-style llvm`).

For each measurement, the primary list is every 32nd source starting at index
0 or 1, in sorted path order. The candidate combines the two lists, sorted,
into one invocation. Each invocation used `-stats-output-dir <directory>`,
`-trace-stats-events` and `-debug-time-expression-type-checking`. User plus system
CPU seconds come from child `getrusage`; compiler timers below are user seconds.
The runs were serial, under `harness/limited`; the cgroup scope was unavailable
and it used ulimit. All three type-checks exited with status 1.

| Primary sources | CPU s | Sema user s | Parse and resolve imports user s | Import resolution events | Semantic analysis events |
| --- | ---: | ---: | ---: | ---: | ---: |
| 38, share 0 | 0.592 | 0.360 | 0.109 | 1,200 | 38 |
| 38, share 1 | 0.680 | 0.438 | 0.117 | 1,200 | 38 |
| 76, merged | 1.132 | 0.853 | 0.122 | 1,200 | 76 |

Every primary file has expression timing entries in both original shares. The
sums of the expression timings by file have medians of 4.29 and 4.32 ms, maxima
of 41.69 and 65.72 ms, and totals of 255 and 316 ms. The five most expensive
files in each share account for 47% and 53% of the expression timing sum. The
cost is uneven, but it is spread over the files; neither share spends seconds
solving a single expression. Expression timers can nest, so their sums are
indicative of concentration and are not additive CPU accounting.

The repeated work is visible in the trace: both original shares resolve imports
for all 1,200 sources, even though their primary files are disjoint. The respective
AST source-buffer counts are 1,229 and 1,226. The merged share resolves imports
1,200 times. Its CPU time is 0.140 seconds (11%) lower than the sum of the two
original shares; semantic analysis time is comparable after merging, while import
resolution time is nearly halved. This measurement does not reproduce the 2–5
CPU seconds per probe reported in the item. As a cross-check, two disjoint 38-file
shares of a separate 1,200-source public Combine sample on the official Linux
Swift frontend took 1.882 and 2.625 CPU seconds, with 1.503 and 2.196 user seconds
in sema and 0.110 and 0.113 in parse/import resolution. Both of those shares
compiled in type-check mode.

## Complete public-source measurement on the ordinary Linux frontend

The Combine sample is also kept in the item worktree, at
`.build/typecheck-cost/host/stage/`. It contains the first 1,200 of every sixth
path in the sorted list of Swift files under `conformance/probes/Combine/`.
On a second run we measured every one of the 32 original shares with
`-stats-output-dir` and `-debug-time-expression-type-checking`. A real `-c`
invocation with all 1,200 inputs and the 38 primaries of share 2 (one output per
primary) returned status 1, with the source diagnostic `value of type 'RunLoop'
has no member 'minimumTolerance'`. The frontends used the ordinary Swift 6.4.3
compiler with the same common flags as above and `-I .build/debug` for the
built modules. They were run serially with `harness/limited`.

| All 32 shares | Result |
| --- | ---: |
| Primary sources together | 1,200 |
| Failed shares | 23 |
| Files receiving error diagnostics | 23 |
| CPU seconds total | 57.059 |
| CPU seconds per primary, mean | 0.0475 |
| CPU seconds per share, min / median / max | 1.307 / 1.611 / 3.212 |
| Sema user seconds total | 46.157 |
| Parse and resolve imports user seconds total | 3.902 |
| AST source-buffer count per share, min / max | 1,243 / 1,264 |

Expression timing entries cover all 1,200 primary files. Their sums by file
have a median of 15.95 ms, a maximum of 164.98 ms, and a total of 26,936 ms.
The top five files together account for 2.82% of that sum. On this stage
neither a few exceptional files nor the repeated imports explain the majority
of the measured CPU time. Sema across disjoint primaries takes most of it.

A further run compared two failing shares with the merged share, using all
three frontend statistics flags. Each of the original shares contained 38
primaries. All three invocations returned status 1.

| Primary sources | CPU s | Sema user s | Parse and resolve imports user s | Import resolution events | Semantic analysis events |
| --- | ---: | ---: | ---: | ---: | ---: |
| 38, share 2 | 1.914 | 1.506 | 0.115 | 1,200 | 38 |
| 38, share 4 | 1.853 | 1.462 | 0.123 | 1,200 | 38 |
| 76, merged | 3.625 | 2.999 | 0.128 | 1,200 | 76 |

The diagnostic multiset for the two separate shares equals that for the merged
share in this particular run (six error diagnostics). The merged share saved
0.142 CPU seconds, or 3.8%, again principally by reducing import resolution.
The comparison fixture below establishes that this equality is not general.

Both experiments are reconstructed failing public-source stages, without the
generated registration table or self-probes. The attempt to generate a full
public-only registration table for the CoreGraphics sample was stopped because
the registry tool requires an empty second probe tree and the implementer hook
refused its creation. The present target build in `tools/build` uses whole-module
optimization, and the fallback's `stage_job` requires a failed job with primary
files. The ordinary Linux frontend measurement covers an entire set of source
shares of a kept failing stage at the requested scale; it does not include the
production runner's generated files. Neither measurement reproduces the
reported 2–5 CPU seconds per primary file, so the costs of the complete
production stage and of its generated files remain unmeasured.

## Why the measured saving cannot be used

The fixture `test_merging_real_frontend_shares_can_change_probe_verdicts` in
`conformance/ProbeKit/Linux/test_settles.py` exercises the real frontend through
`Runner.type_check`. It has three probe sources in different areas. The build
fails in the first probe with an unresolved function. The second probe also
uses an unresolved function and declares a function that collides with a
function in the third probe. With the three original primary shares, both
colliding declarations are diagnosed separately, and the runner leaves all
three probes out. With one merged share, the compiler reports the redeclaration
in the second probe only. The remaining third probe then compiles successfully
by itself. The test checks the full diagnostic strings as the runner attributes
them and the success of the surviving source. Thus reducing the number of
frontends can change both the printed diagnostics and which probes run.

The same collision shows why a primary cannot be omitted simply because that
file did not change: a declaration in another file can affect it. Restricting
the type-check to earlier build errors would miss a probe that the original
fallback leaves out. The shared record's hints identify sources that did not
compile in another package state; they say nothing about previously compiling
sources that now fail. The worktree's own exclusions also carry diagnostics
whose current replacement may differ if the first failed build or type-check
names the same probe. Skipping a trusted exclusion in a staged round, even when
its final verdict remains `build_error`, could change that diagnostic. The
existing runner already avoids staging exclusions when its signatures permit it.

The measured repeated work is import resolution across independent frontend
processes. There is no safe saving established by these measurements: merging
shares changes the fixture's verdict, and restricting them on earlier findings
would discard information the original path can report. Keep the fallback's
behavior as it is. The fixture records the counterexample to the proposed
optimization. The narrow fixture test passed with the official Linux Swift
6.4.3 frontend.
