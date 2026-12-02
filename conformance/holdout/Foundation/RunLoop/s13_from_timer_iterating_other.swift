// SPDX-License-Identifier: Apache-2.0
// S13 with other inputs: a message scheduled from the block of a timer due at once (a past
// constant date of 500), in a mode that also holds a repeating timer with the interval 0.02 so
// that the call goes on iterating: whether the method had been called when one call of
// run(mode:before:) with a limit 0.25 seconds ahead returned.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

private final class Ticks: @unchecked Sendable {
    var count = 0
}

private final class Box: @unchecked Sendable {
    let target: Target
    let mode: RunLoop.Mode
    var scheduled = false
    init(target: Target, mode: RunLoop.Mode) {
        self.target = target
        self.mode = mode
    }
}

func probe_Foundation_RunLoop_s13_from_timer_iterating_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s13_from_timer_iterating_other.Q")
    let box = Box(target: Target(), mode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let ticks = Ticks()
    let tick = Timer(timeInterval: 0.02, repeats: true) { _ in ticks.count += 1 }
    RunLoop.current.add(tick, forMode: mode)
    let source = Timer(fire: Date(timeIntervalSinceReferenceDate: 500), interval: 0, repeats: false) { _ in
        RunLoop.current.perform(#selector(Target.take(_:)), target: box.target, argument: nil, order: 0, modes: [box.mode])
        box.scheduled = true
    }
    RunLoop.current.add(source, forMode: mode)
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.25))
    r.record("scheduled_in_first_call", box.scheduled)
    r.record("calls_after_first_call", box.target.calls)
    tick.invalidate()
    source.invalidate()
    RunLoop.current.cancelPerformSelectors(withTarget: box.target)
    keep.invalidate()
}
