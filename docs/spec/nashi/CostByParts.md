# Processor time by part

Set `NASHI_COST_PARTS=1` in the environment of `nashi run`. The app writes a
block to standard error after each session response. In a CLI session, read
the blocks in the session's `output.log`. Any value of the variable enables
the report. Leave it unset to disable timing.

Each line has six space-separated fields.

```text
nashi-cost <part> <total-ms> <total-calls> <delta-ms> <delta-calls>
```

Totals begin at process start. Deltas cover the interval since the previous
answer, or since process start for the first answer. Add the milliseconds
across the whole block to get process CPU time. A part excludes the CPU
time of any parts nested inside it. Scopes use thread CPU clocks, so work
performed in parallel is counted once per thread. The process total
includes the dynamic loader and CPU outside the measured intervals.
`startup` ends on entry to SwiftUI's `App.main()` or UIKit's
`UIApplicationMain`. For an executable with its own entry point that calls
`UIApplicationMain`, `startup` includes work before that call.
`rest` carries the unassigned CPU time and has zero calls.

`passInitial` and `passLayout` account for the first pass and passes
requested by layout. A timeline-triggered pass uses `passTimeline` and
an input-triggered pass uses `passState`. For an animation-triggered pass,
offset takes precedence over scale, then another value, color, and opacity.
A timeline absorbed by an animation pass still counts its
content evaluation under `timeline`. `animationSteps` also counts steps
that directly update layers without a pass.

The bodies count includes custom view modifier bodies. A callback passed
to `drawLayer` or `clipToLayer` contributes its own CPU time to `canvas`
without increasing the renderer count.

The graphics call counts describe calls into the context. Their processor
time includes work deferred until painting. Trial counts describe actual
one-pixel bitmap trials. Fill checks path coordinates directly and a
layer's contents use the trials of their own operations, so these
operations can report zero trials. Reusing a successful trial also leaves
the trial count unchanged. All parts appear even when their counts are
zero. The report contains fixed part names and numbers.

The CLI can issue a clock-rest request before or after another request.
Each response has its own block. Add the deltas of those blocks to get
the CPU cost of the CLI command.
