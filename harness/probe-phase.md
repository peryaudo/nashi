# The times of the probe phase

`tools/conform` prints a line for each part it builds and runs
(`conformance/ProbeKit/Linux/README.md`, "Times"). This file keeps what the
lines said when the order and the number of parts at once were set (ADR-0372).

## Before and after, 2026-12-25

32 CPUs, 62 GB. The machine was not quiet: other items built and ran probes
all the time, with a load between 40 and 150. So the seconds are longer than
on a quiet machine and the two runs compare only roughly. Public probes only:
the worker who measured may not run the holdout. Each run was of the module
`SwiftUI` (`tools/conform --filter SwiftUI --no-write`, 3,959 probes in 46
parts for the target and one of no public probe for the toolchain) and was
stopped after an hour.

| | 8 parts at once, in module order | 24 held, 8 compiling, longest first |
|---|---|---|
| Load | about 85 | about 80 |
| Parts of 46 that had ended | 45 | 45 |
| When the last of those 45 ended | 1,417 s | 1,312 s |
| Processor seconds of the builds and hosts of the 45 | 5,690 | 5,945 |
| Seconds of builds, summed | 681 | 1,142 |
| Seconds of launches, summed | 6,434 (613 launches) | 10,416 (625 launches) |
| Processors a build and a host kept busy | 0.4 to 1.4, and 0.3 to 0.9 | 0.4 to 0.8 on the longest parts' hosts |

The part that had not ended is `SwiftUI/SymbolImages`, 516 public probes.
Run by itself (same machine, load about 85) it took 2,803 s: one build of
95 s and 40 launches of 2,706 s, at 0.7 processors.

A run of all public probes is 212 parts of the target; neither such run ended
within the hour, on a fresh worktree whose list of probes that do not compile
was still empty.

## What the end waits for

- Builds are a small share of a part: 681 of 7,160 part seconds in the first
  run. A part's time is its host, which runs its probes one after another on
  less than one processor and is launched again after each probe that ends it.
- A part held one of the 8 places from its build to the last launch, so at
  most about 8 processors were at work whatever was left to do. On the quiet
  machine of the earlier figure (1,040 s, 17 to 19 % of 32 processors) that is
  the wait. It is what ADR-0372 removes.
- A long part, `SwiftUI/SymbolImages`, outlasted the other 45 parts of its
  module. ADR-0400 divides its probes among hosts.
- In a landing's check of 2026-12-26, 33 parts made 51 builds in 1,545 s. A
  part of the target is built as one whole module, so its failed job names no
  primary source and no type-check followed it: each probe the list kept out
  that was tried again cost a failed build and a second build. ADR-0400 puts a
  type-check of those probes in place of the failed one.

## A type-check before a part's first build, 2026-12-26

One part of the target, the 520 public probes of `SwiftUI/SymbolImages` that
compile, in a full build, with three probes added that do not, on 32 CPUs.
Each pair was run in turn. Processor seconds are those of the children of the
runner.

| Run | Load | Failed build | | Type-check of the three | |
|---|---|---|---|---|---|
| | | Clock | Processor | Clock | Processor |
| 1 | 50 | 21.6 s | 19.3 s | 1.3 s | 1.7 s |
| 2 | 54 | 33.5 s | 24.2 s | 1.9 s | 1.9 s |

The build that follows is the same in both ways (71.9 and 66.4 s of clock, 84
and 78 s of processor at loads of 62 and 50). Both named the three probes.

## A part divided among hosts, 2026-12-26

The first 150 of those probes on one build, in one host and in three, in turn.
All 150 were `ok` in each of the four runs.

| Run | Load | One host | | Three hosts | |
|---|---|---|---|---|---|
| | | Clock | Processor | Clock | Processor |
| 1 | 31 to 38 | 137 s | 116 s | 65 s | 141 s |
| 2 | 56 to 64 | 184 s | 137 s | 76 s | 147 s |

The clock time falls to 0.47 and 0.41; the processor time rises by 22 and 7 %.

## The builds of a check

Each build prints a line `conform: part-build:` with its part, why it was made,
how many of its part's public probes it left out, and its seconds. The check
retains every part timing and build row when it clips the rest of the verdict
output. The check test exercises both successful and failed runs with a
33-part table.

## What is not divided

- The build of a part: one compiler makes the stage as one module. Parts are
  not made smaller.
- The build of the worktree that a run at once makes first.
- A probe's own time. A part is cut into four pieces a host, so its slowest
  piece bounds what hosts gain.
- The worktree build that prepares the modules before the first serial
  preflight when no earlier part has built them.

## Not measured

- The whole probe phase before and after ADR-0400, and the table of the builds
  of a whole check. An attempt of the public probes of `SwiftUI` at a load of
  300 was still in the build of the worktree after 30 minutes and was stopped.
- A quiet machine.
- A run with the holdout, including the repository-wide comparison with
  `tools/conform --same-as-serial`.

ADR-0337 assigns the whole-phase measurements, the full build table, and any
run with the holdout to the console.

## Serial and concurrent verification

The focused runner tests (`test_checks_first`, `test_parttimes`, and
`test_at_once`) passed all 43 cases, including a serial and concurrent
comparison and a timed part that runs first in one host and then in several
hosts. The compiler-job parser passed all four cases in `test_typecheck_job`.

For ImageIO, `tools/conform --filter ImageIO --no-write --json` printed
identical reports for 1,140 public verdicts with and without
`NASHI_CONFORM_SERIAL`. Both runs exited 1. Each had one target part and one
toolchain part containing only runner self-checks.

QuartzCore also printed identical reports for 923 public verdicts, with exit
status 1 in both modes and the same division into two parts. Its concurrent
target part omitted the same 12 probes in one build. The serial target part
needed a failed build and a retry to find them.

CoreGraphics had 20 target parts and one toolchain part. The 5,130 public
verdicts and the separate regression verdicts matched, with exit status 1 in
both modes. Its serial target run took 1,621 seconds and used 21 builds. The
concurrent target run used 20 builds and carried forward the same two target
compile exclusions. These runs checked verdicts and build counts. The
before-and-after timing measurements are the paired runs above.

CoreText matched all 852 public verdicts and exited 1 in both modes, with one
target part and one toolchain self-check part. Three public diagnostic details
differed between the reports. The concurrent run was retried on its own after
the combined command reached the harness's one-hour limit.

Combine split into 23 target parts. The serial public command completed in
2,525 seconds on the work build. Both modes exited 1 and matched all 7,341
public verdicts and the separate regression verdicts. The target used 24
builds in serial mode and 23 concurrently, with the same three compile
exclusions.

UIKit split into 33 target parts and one toolchain part with 136 public
probes. The serial public command completed in 1,483 seconds on the work
build. Both modes exited 1 and matched all 6,925 public verdicts. One public
diagnostic row differed. The target went from 51 builds to 33 with the same
241 compile exclusions, and the toolchain went from two builds to one with
the same 136 exclusions.

The public runs reported that the shared-record lock could not be opened.
They exercised the worktree's compile exclusions. The focused tests cover
subdivision using earlier phase timing and preflight on stale exclusions.
ADR-0405 extends that preflight to toolchain slots, serial parts, and
one-part runs without a slot.
