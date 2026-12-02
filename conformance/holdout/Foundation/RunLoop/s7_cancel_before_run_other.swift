// SPDX-License-Identifier: Apache-2.0
// S7 with other inputs: a message scheduled with the argument nil and the order 4, cancelled with
// the same selector, target, and nil before any run, is not sent.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s7_cancel_before_run_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s7_cancel_before_run_other.Z")
    let target = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 4, modes: [mode])
    RunLoop.current.cancelPerform(#selector(Target.take(_:)), target: target, argument: nil)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.12)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("calls", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
