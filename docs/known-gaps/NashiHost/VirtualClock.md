<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: NashiHost/VirtualClock

Behavior: [the virtual clock](../../spec/NashiHost/VirtualClock.md).

- `CACurrentMediaTime()` has its entry and its compile probe
  (`QuartzCore/CATransaction/compile_CACurrentMediaTime`), and the probe fails until the function is declared.
  Its value is open, not verified against the oracle: no probe records which origin it counts from or how it
  relates to `ProcessInfo.systemUptime`.
- No animation is drawn over time yet (`SwiftUI/Animations`), so none reads the clock.
- `DispatchSource.makeTimerSource` of an app, `DispatchTime.now()`, `DispatchWallTime.now()`, `ContinuousClock.now` and
  `SuspendingClock.now` read the machine's clock. The first is armed by `dispatch_source_set_timer` on a source that
  is changed and cancelled afterwards, which takes a replacement of the source itself; the others are what the waits of
  semaphores, groups and libdispatch are measured on, which a clock that stands still would never end. A
  `DispatchTime.now() + d` given to the queue's scheduler of Combine is not on that scheduler's scale.
- `asyncAfter` and `Task.sleep` follow the clock in a program that links NashiRuntime before libdispatch, which what
  `nashi build` makes does.
- A wait of the C library for a `Date` (`Thread.sleep(until:)`, `NSCondition.wait(until:)`, lock limits) lasts as long
  in real time as the date is ahead on the clock, and does not move it. A semaphore that waits on the main thread for a
  block behind `asyncAfter` waits out its limit.
- A run loop on the main thread that waits for a limit past the 5 seconds of the last input, outside a block of the
  main queue, waits until a command moves the clock; a program without one (`nashi run --wait`) then hangs.
- The clock runs on the main queue: a program whose main thread blocks or never serves it gets no timer fired by time.
- Dates of files and other values the system stamps are the machine's.
