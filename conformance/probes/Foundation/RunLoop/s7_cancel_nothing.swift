// SPDX-License-Identifier: Apache-2.0
// S7: cancelPerform(_:target:argument:) with nothing scheduled returns and leaves a message that is
// scheduled afterwards to be sent.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s7_cancel_nothing(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s7_cancel_nothing.A")
    let target = Target()
    RunLoop.current.cancelPerform(#selector(Target.take(_:)), target: target, argument: nil)
    r.record("returned", true)
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 0, modes: [mode])
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while target.calls == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("calls", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
