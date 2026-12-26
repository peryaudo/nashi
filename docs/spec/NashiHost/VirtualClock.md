<!-- SPDX-License-Identifier: Apache-2.0 -->
# The virtual clock of a session (version 1)

Nashi's own behavior (PROMPT.md §8 "Determinism" and §8.1). No Apple API behavior is defined here.

## Which programs have it

`nashi run` gives the app the variable `NASHI_CLOCK=virtual`, and the probe runner gives the host of the probes built
for the Nashi target `NASHI_CLOCK=loops` ("In the probe host"). A program without the variable keeps the machine's time,
unit tests among them, as do the probes built against the toolchain's Foundation, which does not read this clock, and
those of the areas whose probes measure real threads, sockets, processes or a sound device
([the list](../../../conformance/ProbeKit/Linux/runner.py), `MACHINE_CLOCK`). So does a session run with `--audio device`,
since a sound device plays in the machine's time. On the simulator a probe runs in real time.

## What reads it

- `Date()` and what is built on it, `ProcessInfo.systemUptime`, and so the timestamps of touches.
- `CACurrentMediaTime()`, on the scale of the uptime.
- `RunLoop` and `Timer`, `TimelineView`, Combine's `Timer.publish`, run-loop, operation-queue and dispatch-queue
  schedulers, and the trigger dates and deliveries of local notifications.
- `DispatchTime.now()`, `DispatchWallTime.now()`, `ContinuousClock.now` and `SuspendingClock.now`. The two clocks of
  Swift concurrency read one uptime with `DispatchTime`.
- `DispatchQueue.asyncAfter` (deadline and wall deadline), a dispatch timer source that fires once, and `Task.sleep`
  and `Clock.sleep` with and without a tolerance; a tolerance does not move the time of the wake.

A delay is exact: `.now() + d` ends `d` after the session's time at the `now`, and the machine's time between the `now`
and the call does not enter it.

A repeating timer source, `wait` with a timeout or wall timeout on a dispatch semaphore, group or work item, and the
limits of a load that reaches a server keep the machine's time: a deadline made from the session's `now` is taken as
far from the machine's now as it is from the session's at the call
([URLSessionLive](../Foundation/URLSessionLive.md), "Time and connectivity"). A loop that waits for `now` to pass a
deadline, with nothing that moves the clock, does not end.

The pinned toolchain (Swift 6.4.3) takes `now` for `DispatchTime` and `DispatchWallTime` by `dispatch_time` and
`dispatch_walltime`, which NashiRuntime replaces. C's `dispatch_time` with the base `DISPATCH_WALLTIME_NOW`
(dispatch/time.h) takes the wall clock's `now` too, and reads the session's. The two clocks of Swift concurrency take
it by `swift_get_time`, which libswift_Concurrency calls inside itself (swiftlang/swift,
`stdlib/public/Concurrency/Clock.cpp`); NashiRuntime replaces that library's import of `clock_gettime`, before the
program starts. A program that reads `clock_gettime` or another C clock itself reads the machine's time.

The session begins at 2026-01-01T12:00:00Z; uptime begins at 1000 seconds.

## Modes

- `settled` (default). The clock moves only to a deadline something waits for. The launch and each input let it go at
  most 5 seconds from where it then is: `tap`, `type`, `set`, `lifecycle`, `network`, `permission`,
  `notification tap`, a finger lifted or a key pressed by a live client, and the arrival of the accessibility client.
  From the `began` of a live client's finger that reaches a view until the last such finger of all clients is up or
  cancelled, the clock runs with the machine's instead, neither faster nor slower: timers fire and touch timestamps
  differ as they would on a device, also while other threads work, and a command returns once what is due by then has
  run, without moving the clock on (`clock advance` and `set` still move it). After the lift it settles as after any
  input. A session that no live client touches is not affected.
- `manual`. It moves only by `nashi clock advance` and `set`, and stands still under a finger. What is due at once
  still runs.
- `realtime`. It moves with the machine's monotonic clock, neither faster nor slower, from the time it shows when
  the mode is set: timers, animations and audio positions advance without a command. What is due is run within a few
  milliseconds on an idle app; an app whose main thread is busy, or is taking a screenshot, runs it late, as on a
  device, while the clock goes on. Leaving the mode, the clock goes on from the time it shows, by the rules of the
  new mode. Two runs need not give the same values.

While the clock runs with the machine's (in `realtime`, and under a finger), a command returns once what was due when
it asked has run, whatever has come due since, and it waits for no other thread.

At one deadline a timer of a run loop fires before a block of a queue. An input command returns, and `tree` and
`screenshot` read, only when nothing more is due within reach. The clock moves, or says so, only while no other thread
of the app runs or waits for a CPU, behind what is queued on the main queue, and after an input and before it rests it
gives 20 ms of real time more. Work that sleeps in the system longer than that, as a request to a far server, and waits
for no deadline of the clock is not waited for. A thread that never stops is given up on after some seconds.

Where only a timer of a run loop is due at the next deadline, the clock waits no real time for that: the loop says when
it has fired the timer, and the next turn follows behind what is queued. So a fast timer costs a command its callouts
and drawing, and a busy machine does not add a wait for each of its deadlines.

A main run loop run from inside a block of the main queue (an input's handler, an `asyncAfter` block) can be served no
command, so it moves the clock itself, in `manual` mode too: to its next timer, its limit or the next block the clock
holds, whichever is first, once the other threads are idle. While the clock runs under a finger it waits for them
instead.

## In the probe host

No command is served and no input comes, so no driver runs and there is no mode: the main run loop moves the clock
where it would wait. It first serves what is queued and due, then waits in real time until no other thread of the
process runs or waits for a CPU, serves what those queued, and goes to the first of the next timer of a running loop,
the next block the clock holds and the limit of its run. A deadline that becomes due during this selection gets
another turn before the clock moves. Overdue deadlines on other run-loop threads are left to their owners, so those
deadlines do not hide future ones. So `ProbeRunLoop.run(for:)` and `run(until:timeout:)` end after
exactly their virtual time whatever the machine's load, and a run with nothing to wait for is at its limit at once. A
run that has reached its limit still serves what is due at that time. `turn` moves nothing.

Its `Date()` begins at the machine's date and time, not at the session's: a probe that shows a date near `Date()` is
compared with what the simulator showed on the day it recorded. From there only the clock moves it.

Each reading of the clock moves it by 1 µs, so that no two readings are the same, as on a machine: a date made from
`Date()` and compared after other readings lies behind them.

The host's limit of 10 seconds a probe counts the machine's time.

## Commands

- `nashi clock` prints `time: <ISO 8601>` and `mode: <mode>` (`--json`: `{"time", "mode"}`), once the clock is at rest.
- `nashi clock advance <seconds>`: finite, positive, at most 366 days. It stops at each deadline on the way; after
  20,000 of them the rest is one step, and a repeating timer fires once for it. It ends the 5 seconds of an earlier
  input, so the clock reads exactly that much later. While the clock runs with the machine's, it reads that much
  later plus the time that has passed: it stops at each deadline as above and then makes up the machine's time the
  advance took.
- `nashi clock set <ISO 8601 with a zone>`, years 1970 to 2199. Forward is an advance. Backward changes what `Date()`
  reads; what is waited for stays as far off as it was.
- `nashi clock mode settled|manual|realtime`.

## Wire format

Request bytes of `requests.sock` ([SessionRequests](SessionRequests.md)):

- 19, no payload: answered with an empty success once the clock is at rest.
- 20, a payload of at most 64 bytes: `status`, `advance <nanoseconds>`, `set <seconds since 2001-01-01T00:00:00Z>` or
  `mode settled|manual|realtime`. The success payload is `<mode> <seconds since 2001-01-01>` once at rest. A server that does
  not run the clock answers 19 with success and 20 with an error.
