// SPDX-License-Identifier: Apache-2.0
// S10: cancelPerformSelectors(withTarget:) for a target with nothing scheduled returns and leaves a
// message of another target to be sent.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s10_cancel_all_nothing(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s10_cancel_all_nothing.A")
    let idle = Target()
    let busy = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: busy, argument: nil, order: 0, modes: [mode])
    RunLoop.current.cancelPerformSelectors(withTarget: idle)
    r.record("returned", true)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while busy.calls == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("other_target_calls", busy.calls)
    r.record("idle_calls", idle.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: busy)
    keep.invalidate()
}
