// SPDX-License-Identifier: Apache-2.0
// S4 (as B7): whether sending a scheduled message ends a run: a mode kept non-empty by a timer never
// due, one message scheduled for it, run with a limit 0.4 seconds ahead: the result, the calls,
// and (margin) whether the call came back before the limit.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s4_message_ends_run(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s4_message_ends_run.A")
    let target = Target()
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 0, modes: [mode])
    let limit = Date().addingTimeInterval(0.4)
    let result = RunLoop.current.run(mode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("result", result)
    r.record("calls", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
