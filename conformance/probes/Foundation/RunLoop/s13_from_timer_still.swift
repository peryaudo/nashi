// SPDX-License-Identifier: Apache-2.0
// S13: a message scheduled from the block of a timer due at once, for the mode that is running, in
// a mode that holds nothing else but a never-due timer: whether the method had been called when
// one call of run(mode:before:) with a limit 0.3 seconds ahead returned, and after a second call
// with a limit 0.2 seconds ahead.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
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

func probe_Foundation_RunLoop_s13_from_timer_still(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s13_from_timer_still.A")
    let box = Box(target: Target(), mode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let source = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
        RunLoop.current.perform(#selector(Target.take(_:)), target: box.target, argument: nil, order: 0, modes: [box.mode])
        box.scheduled = true
    }
    RunLoop.current.add(source, forMode: mode)
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.3))
    r.record("scheduled_in_first_call", box.scheduled)
    r.record("calls_after_first_call", box.target.calls)
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.2))
    r.record("calls_after_second_call", box.target.calls)
    source.invalidate()
    RunLoop.current.cancelPerformSelectors(withTarget: box.target)
    keep.invalidate()
}
