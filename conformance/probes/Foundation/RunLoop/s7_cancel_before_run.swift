// SPDX-License-Identifier: Apache-2.0
// S7: a message cancelled with the same selector, target, and argument before any run is not sent.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s7_cancel_before_run(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s7_cancel_before_run.A")
    let target = Target()
    let argument = NSObject()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: argument, order: 0, modes: [mode])
    RunLoop.current.cancelPerform(#selector(Target.take(_:)), target: target, argument: argument)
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
