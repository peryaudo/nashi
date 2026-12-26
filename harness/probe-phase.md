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
- What remains is a long part: `SwiftUI/SymbolImages` outlasts the other 45
  parts of its module. It is one area and one launch sequence; no single probe
  of it was found to be the cause. Dividing it would put its probes into hosts
  other than today's, which this change does not do.

## Not measured

- A quiet machine, before or after.
- A run with the holdout.
- `tools/conform --same-as-serial` of the repository's probes, which runs the
  holdout. The stand-in comparisons of `test_at_once.py` pass.
