<!-- SPDX-License-Identifier: Apache-2.0 -->
# Landing latency evidence

The item reports a 68-minute median for failed `harness/land` calls and a
64-minute median for successful calls over 15 hours on 2026-12-26. These
medians do not identify the failed units, when their commands finished, or
what processor time extra pre-landing tests would have used.

The item worktree did not contain the per-landing records for the period
starting 2026-12-24. No historical landing is classified here, and no
cost-benefit comparison for the extra test selection could be made.

The new reports expose two measurements for future comparisons.
`phases.ended_early_s` is wall time through check cleanup. The extra test
processor seconds in the pre-landing report include extra work on successful
landings. Pre-landing budget deferrals remain in that report.
