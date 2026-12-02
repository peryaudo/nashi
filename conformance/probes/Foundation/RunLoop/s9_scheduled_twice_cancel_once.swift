// SPDX-License-Identifier: Apache-2.0
// S9: the same message scheduled twice and cancelled once: how many times it is sent.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s9_scheduled_twice_cancel_once(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s9_scheduled_twice_cancel_once.A")
    let target = Target()
    let argument = NSObject()
    let take = #selector(Target.take(_:))
    RunLoop.current.perform(take, target: target, argument: argument, order: 0, modes: [mode])
    RunLoop.current.perform(take, target: target, argument: argument, order: 0, modes: [mode])
    RunLoop.current.cancelPerform(take, target: target, argument: argument)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.1)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("calls", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
