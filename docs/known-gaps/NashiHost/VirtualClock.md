<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: NashiHost/VirtualClock

Behavior: [the virtual clock](../../spec/NashiHost/VirtualClock.md).

- The value of `CACurrentMediaTime()` is not verified against the oracle: no probe records which origin it counts from
  or how it relates to `ProcessInfo.systemUptime`, whose scale Nashi gives it.
- A session of `nashi run --audio device` has no virtual clock: it keeps the machine's time, and `nashi clock`,
  `clock mode realtime` among its forms, is refused.
- A repeating timer of `DispatchSource.makeTimerSource` keeps the machine's time: the clock would have to run its
  handler for every period it passes, which arming the source once for now does not.
- The waits of dispatch semaphores, groups and work items keep the machine's time: a clock that stands still would never
  end them.
- `asyncAfter`, `Task.sleep`, one-shot timer sources and the `now` of `DispatchTime` and the concurrency clocks follow
  the clock in a program that links NashiRuntime before libdispatch, which what `nashi build` makes does.
- A wait of the C library for a `Date` (`Thread.sleep(until:)`, `NSCondition.wait(until:)`, lock limits) lasts as long
  in real time as the date is ahead on the clock, and does not move it. A semaphore that waits on the main thread for a
  block behind `asyncAfter` waits out its limit.
- In `manual` mode the clock also moves where the main run loop blocks inside a block of the main queue, without a
  command: it could otherwise never end, as no command is served meanwhile. A block for the main queue that falls due
  in such a wait runs when the blocking one has returned.
- A run loop on the main thread that waits for a limit past the 5 seconds of the last input, outside a block of the
  main queue, waits until a command moves the clock; a program without one (`nashi run --wait`) then hangs.
- The clock runs on the main queue: a program whose main thread blocks or never serves it gets no timer fired by time.
- Dates of files and other values the system stamps are the machine's.
- Review finding open, not verified against the oracle: `Sources/NashiRuntime/SessionClock.swift`:754: Repeated `wait(timeout:)` calls on a dispatch semaphore, group or work item with one shared `DispatchTime` or `DispatchWallTime` deadline, in a session or the probe host: each call waits the whole distance from the session's now again, so a later call does not time out at once after the deadline has been used up.
