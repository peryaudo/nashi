// SPDX-License-Identifier: Apache-2.0
// S10: cancelPerformSelectors(withTarget:) cancels the two messages of one target, with different
// selectors and arguments, and leaves the message of another target.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls: [String] = []
    @objc func take(_ argument: Any?) { calls.append("take") }
    @objc func other(_ argument: Any?) { calls.append("other") }
}

func probe_Foundation_RunLoop_s10_cancel_all_for_target(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s10_cancel_all_for_target.A")
    let cancelled = Target()
    let kept = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: cancelled, argument: NSObject(), order: 0, modes: [mode])
    RunLoop.current.perform(#selector(Target.other(_:)), target: cancelled, argument: nil, order: 1, modes: [mode])
    RunLoop.current.perform(#selector(Target.take(_:)), target: kept, argument: nil, order: 0, modes: [mode])
    RunLoop.current.cancelPerformSelectors(withTarget: cancelled)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.1)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("cancelled_target", cancelled.calls)
    r.record("other_target", kept.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: kept)
    keep.invalidate()
}
