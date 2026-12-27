# Priority of item runs, version 4

What the first app's build waits for is not to be slowed by the other items (ADR-0279,
ADR-0352). `tools/dispatch`, `tools/next-work`, `tools/load` and `harness/oracle-daemon`
follow this document; `harness/tests/test_run_priority.py`, `test_next_work.py` and
`test_dispatch.py` (`LoadTest`, `FirstAppDispatchTest`, `FirstRankDispatchTest`) test it, and
`test_land_builds.py` (`LineBuildPriorityTests`) the build of a landing;
`test_start_on_a_full_machine.py` the full processors, the landing left and the events.

## Whose item it is

An item is the first app's when its line in `BACKLOG.md` stands under a heading that
begins `## M<n> First app first`, and by nothing else (harness/next-work.md). The planner
keeps every such line, and only such lines, under one.

## The first rank

The first open or stuck line of kind `app` under such a heading is of the first rank, and so
is every open or stuck line it reaches by `after=`, over any number of steps, under any
heading (harness/next-work.md). While there is such an `app` line, the first rank alone has
the priority and the places below: a first-app item outside it is treated as every other
item, a repair of the harness or a look the build does not need among them. Without one, the
rank is that of the heading: every first-app item has them. `tools/dispatch status` lists the
first rank and marks the runs of lower priority. `tools/next-work` computes the rank from the
committed backlog at every tick, so a line can join or leave it between two ticks. A run
keeps the priority it was started with: none may raise its own again, and none is lowered
while at work.

## The lower priority

The dispatcher starts the run of every item outside that rank through `nice -n 5`, so the
whole process tree of the run has it: a process keeps its niceness across `fork`, `setsid` and
`systemd-run --scope`, and the scopes of `harness/limited` and of `harness/long-run`
commands lie beside the run's own in `nashi.slice`, which does not enable the cpu
controller for them, so the kernel weighs their threads against each other. It is a
share, not idleness: a thread at nice 0 has weight 1024 and one at nice 5 has 335, so
where both compete for a processor the first gets three times the time of the second, and
the second still runs. A processor nothing else wants is the second's whole. The planner,
the nightly and the confirmations are no item runs and keep the dispatcher's priority.

A CPU weight on a cgroup was not used: `harness/limited` moves its command into a scope
of its own, where a weight set on the run's cgroup does not follow it.

## A service that outlives its run

No process here may raise its priority again. The oracle daemon serves every item, so one
started at a lower priority starts itself again as a transient service of the user's
systemd manager, with the same environment and streams, and waits for it. The service
runs at the manager's priority and goes on when the run ends. Where no service can be
made, it says so and runs as started. A new service of this kind does the same.

## The build of a landing in line

Every other landing waits for the build of the one that holds the line
([land-result.md](land-result.md), "The line"), those of the first rank too. So
`tools/build --build-tests` of the line runs at normal priority whoever holds
it (ADR-0373): from a run of lower priority, in a transient service of the
user's systemd manager, in the slice of the landing and with its memory limit,
environment, working directory and output, and the landing has its exit status.
Unlike the oracle daemon the service is bound to its landing. A keeper in
it (`harness/landing_line.py --build`) reads a pipe that only the landing
holds. When the landing ends, is stopped or is killed, the keeper kills
everything the build started, also what `harness/limited` moved into scopes of
its own. What a finished build left behind has five seconds to end by itself.
Where no service can be made, the landing says so and builds as started.
Nothing else of the landing changes its priority, so the time limits below
stand.

## Places

While a line stands under a first-app heading (`first_app_listed` of the queue), and so
while a line of the first rank stands in the backlog, an item outside the rank is started
only if two of the items at work
(`NASHI_MAX_ITEMS`) and two of the worktrees (`NASHI_MAX_WORKTREES`) stay free
(`tools/load --beside-first-app`). An item of the first rank is started however busy the
CPUs are, whether or not a run of lower priority is at work, up to 12 items at work (see "Full
processors") (`tools/load --first-app <slug>...`;
the options of `tools/load` keep the names they had when the rank was the heading).
The number of items at work is the same as before. The memory limit holds for every item. An
item without room does not hold back a later one that has it.

## Full processors

More items on a full machine land fewer (ADR-0382). Beyond 12 items at work, an item
of any rank is started only while the CPU without the kept work
build is below `CPU_BUSY` and was below it on average over the last 15 minutes. So the
exception above for the first rank holds only up to 12. The setting `NASHI_FULL_CPU_ITEMS`
changes the 12. The average is of the samples `tools/profiler` keeps: they must reach back
over the whole 15 minutes with no gap above 60 s, or no item is started beyond 12, also
while no profiler runs.

A landing waiting for another item to land before its check, or for a place to check,
takes no place toward these 12 while it only waits. It still counts toward
`NASHI_MAX_ITEMS` and `NASHI_MAX_WORKTREES`, with the same memory limit. Rebase trials,
checks, waits for locks, the line for the build after the check, and waits for a clean
root checkout all count as work. Several waiters can go on together and temporarily
take more than 12 places. They all go on, and a full machine admits no more items
until fewer than 12 places are taken.

`harness/landing_line.py` publishes each wait as a locked ticket in
`.git/nashi-landing-wait/`. The name records monotonic time and the process ID as
for the landing line. The UTF-8 contents are the item ID. The ticket counts only
while the process is live and running and holds its lock. The owner removes it on
leaving the wait, and readers remove unlocked tickets left by dead processes.
For check admission the same ticket covers the first refusal through all
subsequent queue polls, until admission or departure from the queue.
An unreadable ticket leaves its item counted as work. `tools/load` reports
`landing_waiting` alongside the oracle wait count `waiting`, and
`tools/dispatch status` marks the waiting runs.

## A landing left

Among runnable items of the same rank, one whose recorded phase is Land starts before the
others, in the order of the backlog: its branch is there, its last run ended for a cause
outside the item after Review, and its goal is unchanged ([item-result.md](item-result.md)).
This moves no item past one of the other rank.

## What the events record

`item-started` and `item-ended` carry `load_15_min` (the load average over 15 minutes),
`cpu_pressure_some_avg300` (`some avg300` of `/proc/pressure/cpu`, absent where the kernel
does not give it) and `land_items` (the items at work whose flow is in its Land phase, not
counting the one that starts or ended; `null` when a run's log cannot be read).
They also carry `landing_waiting`, the number of items with live landing wait tickets.
The start event's `load` includes the counts used for its admission decision.

### Before landing wait tickets

On 2026-12-27 UTC, the last six complete hours sampled for this change gave the
following figures. Starts and landings come from `events.jsonl`. Peak in Land is
the largest `land_items` sampled at an item start or end. CPU places held is the
range of `load.items - load.waiting` sampled at that hour's `item-started` events,
before each new item starts. For the hour after landing, use the same start
events and also subtract `load.landing_waiting`. Wait minutes sum
the portions of matched peer and check waits in retained run logs that overlap
each hour, rounded to the nearest minute. One minute with two items waiting
counts twice. Pruned logs and waits without an end marker are missing, so the
minutes are a lower bound. The older events do not carry a live waiter count.

| Hour UTC | Starts | Landed | CPU places held | Peak in Land | Logged wait minutes |
|---|---:|---:|---:|---:|---:|
| 07:00 | 3 | 2 | 12–14 | 11 | 31 |
| 08:00 | 7 | 7 | 10–15 | 10 | 113 |
| 09:00 | 11 | 2 | 10–14 | 11 | 181 |
| 10:00 | 1 | 1 | 13 | 12 | 292 |
| 11:00 | 5 | 2 | 11–13 | 12 | 179 |
| 12:00 | 6 | 3 | 10–11 | 12 | 86 |

## Time limits measured by the clock

A thread at the lower priority gets at least 335/1024 of what it would get at nice 0
beside the same threads, so work on a full machine takes at most about 3.1 times as long
as the same work did before this rule. A limit holds if three times its usual duration on
a full machine stays within it. Where that was not clear and passing the limit fails a
test, the limit is raised. The verdicts rest on that bound and on the figures below; the
limits' own durations were not measured one by one.

The lower priority is that of every run outside the first rank, so the verdicts below, and
what "Waits inside probes" leaves open, now hold for first-app items outside the rank too.
The bound and the figures for nice 5 do not depend on which item a run is for.

A short wait is not covered by the bound: it is lost when the thread is not scheduled in
time. Measured on 2026-12-21 at a load of 60 on 32 CPUs, on one CPU shared with three busy
loops of normal priority, 300 handoffs between two processes took at nice 5 at most 18 ms
with 0.2 ms of work each and 49 ms with 2 ms (6 ms and 14 ms at nice 0).

| Limit | Where | Verdict |
|---|---|---|
| one probe, 10 s | `runner.DEFAULT_TIMEOUT`, the self-check's probes included | holds: the time its main thread waits for a processor, which is what a lower priority adds, is not counted (`conformance/ProbeKit/Linux/README.md`, "The time of a probe"; ADR-0281) |
| a probe's run-loop wait for something that must happen, up to 1 s, most often 40 to 60 ms | `ProbeRunLoop.run(until:timeout:)` and `run(for:)` | does not hold for certain: the shortest are under the 49 ms above. Not raised here: see "Waits inside probes" |
| a probe's window that must close before an event, the same calls | as above; `Combine/FoundationIntegration/*_dated_future` waits 75 ms for work due in 200 ms | holds where the event lies further past the window than a late wake-up, as the 125 ms there does against the 49 ms above; a narrower gap does not hold for certain. A longer wait would make these fail, so no host lengthens one |
| a probe's own wait for work on another thread, 80 ms to 10 s | `DispatchSemaphore`, `DispatchGroup` and `NSCondition` waits in probes | holds where something must happen: they wait for a callback or a block, and the shortest is 80 ms against the 18 ms above. Where a wait must run out before an event, the verdict of the window above |
| one oracle cache discard, 360 s (was 120) in the broker, 390 s (was 130) for its caller; 600 s unsupervised | `agent-run` `DISCARD_SECONDS`, `conform` `SUPERVISED_FORGET_TIMEOUT` and `FORGET_TIMEOUT` | the first two raised: a discard takes 12 s on a quiet machine, too near 120 s on a full one at the lower priority. 600 s holds |
| git reading history for the judge, 120 s | `judge.py` | holds: it is a part of the discard's 12 s, or less |
| one probe by the wall clock, 600 s | `HostWatchdog.wallBoundSeconds`, `runner.WALL_BOUND` | holds: sixty times the counted limit |
| a host whose journal does not grow, the wall-clock bound and 90 s (was 30) | `runner.WALL_BOUND`, `Runner.launch_allowance` | holds: past it the probe running is `timeout` |
| one fuzz batch, 360 s (was 120) | `fuzzlinux.DEFAULT_TIMEOUT` | raised: past it the batch fails the fuzzer's check |
| finding probes that do not compile, 3,600 s | `runner.MAX_BUILD_SECONDS` | holds: builds take minutes, and it is met only where many probes fail to compile |
| type-check, 4,000 s; `swift package`, 300 s; git, 60 and 300 s; `harness/limited --limits`, 60 s | `conform`, `runner.py`, `judge.py` | holds: minutes at most for the first, seconds for the others |
| a compiler or program command, 900 s and 3,600 s; acceptance, 1,800 s a build and 60 s a program; acceptance as a whole, 86,400 s | `target.py`, `TargetTestBuild.swift`, `toolchain/acceptance/run` | holds: a build takes minutes, a program seconds |
| waits and bounds of the tests of tools, judges and Swift targets, 2 to 600 s | `harness/tests`, `tools/comparator`, `conformance/ProbeKit`, `toolchain`, `Sources/*/Tests`, `Tests/` | holds: each waits for work that takes a fraction of its bound; those that must pass the bound do so at any speed |
| a built app's `nashi` command, the app build included, 180 s | `tools/app-scenario` `replay`, `tools/app-launch-log` `compare` | holds: a cold build of the first app, after `make build`, took 17 s at nice 5; the checks build it and smaller apps |
| a tree capture until four in a row agree, 30 s | `tools/app-scenario` `capture` | holds: the captures that settled took 2.2 to 4.2 s at nice 5 and 3.1 to 4.0 s at nice 0. The first app's two steps that never settle ran out at both |
| an app's active marker in its log, 30 s | `app_launch.wait_log`, from `app-launch-log` | holds: the app writes it while starting, and starting takes under a second (next row) |
| reaching an app's request server, 2 s | `nashi` `session_request` | holds: the server of the first app, with its fixtures, was there 0.12 to 0.15 s after `nashi run` at nice 5, as at nice 0 |
| each socket operation of a request, 5 s | `nashi` `session_request` | holds: 89 tree requests of one replay had a median of 0.4 s and a maximum of 1.0 s at nice 0, and of 0.2 s and 1.9 s at nice 5. A screenshot request was not timed |
| sessions' socket reads and writes, 2 s | `SessionTransport` | holds: a waiting thread is scheduled within milliseconds at either priority |
| one `long-run` command of an agent, 3,600 s | `long_run_worker.py` | holds: a `make build` took 10 to 12 minutes on a full machine |
| a flow's command, 8 h; an agent's step, 6 h; git in the flow, 10 s; a long-run start, 10 and 25 s; a hook, 60 s | `run-flow`, `agent-run` | holds |
| waiting for a root checkout being written, 30 s | `harness/land` | holds: it waits for a commit, which takes seconds |
| the end of a cancelled run, 2 s and 15 s | `run_reaper.py`, `dispatch` | holds: they only signal and collect processes |
| waiting for the oracle, 300 to 7,200 s | `oracle-request` | does not depend on this machine's CPU |
| a lock of a build slot, 5 s | `runner.SLOT_WAIT` | holds: it covers a `fork` before its `exec` |

## Waits inside probes

A probe waits in real time both for what must happen and for what must not have happened
yet, and its host cannot tell the two apart. Lengthening every wait saves the first and
breaks the second, so no wait is lengthened; only the probe can say which it means. On
2026-12-21, at a load of 46 to 60 on 32 CPUs and at nice 5, every public probe on
`conformance/PASSING.txt` of `Foundation/URLSession`, `Foundation/Threading`,
`Foundation/Progress`, `Foundation/RunLoop` and `Combine/FoundationIntegration` passed.
That is one run of five areas, not a bound.

The probes' short fixed windows, `run(for:)` under 100 ms, were left as they are. In the
public probes of `Combine/FoundationIntegration`, `Combine/Future`,
`Combine/URLSessionPublisher` and `Foundation/RunLoop` they mostly guard what must not
have happened yet, or wait for work the probe's own thread does. Most others are in UI
and `SwiftData/Query` probes, which record what has happened after a settle and often
have no event to wait for. Those are not guaranteed: a thread kept off the processor for
a whole window records the event as missing. The 49 ms above is a handoff between
processes and does not measure that case. Replacing the windows would mean a new oracle
record for each probe changed, and no listed probe has been seen to fail from them.

The figures for a built app were measured on 2026-12-21 at a load of 38 to 50 on 32 CPUs,
on the first app as `main` builds it.

A flaky result from any of these is handled as every flaky test is (PROMPT.md §4.2).
