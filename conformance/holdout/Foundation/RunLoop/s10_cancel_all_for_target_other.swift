// SPDX-License-Identifier: Apache-2.0
// S10 with other inputs: cancelPerformSelectors(withTarget:) cancels three messages of one target
// scheduled for two modes and leaves the two messages of another target.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls: [String] = []
    @objc func take(_ argument: Any?) { calls.append("take") }
    @objc func other(_ argument: Any?) { calls.append("other") }
}

private func spin(_ mode: RunLoop.Mode, seconds: TimeInterval) {
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(seconds)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    keep.invalidate()
}

func probe_Foundation_RunLoop_s10_cancel_all_for_target_other(_ r: Recorder) {
    let x = RunLoop.Mode("probe.RunLoop.s10_cancel_all_for_target_other.X")
    let y = RunLoop.Mode("probe.RunLoop.s10_cancel_all_for_target_other.Y")
    let cancelled = Target()
    let kept = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: cancelled, argument: nil, order: 0, modes: [x])
    RunLoop.current.perform(#selector(Target.other(_:)), target: cancelled, argument: NSObject(), order: 0, modes: [y])
    RunLoop.current.perform(#selector(Target.take(_:)), target: cancelled, argument: NSObject(), order: 2, modes: [x, y])
    RunLoop.current.perform(#selector(Target.take(_:)), target: kept, argument: nil, order: 0, modes: [x])
    RunLoop.current.perform(#selector(Target.other(_:)), target: kept, argument: nil, order: 1, modes: [y])
    RunLoop.current.cancelPerformSelectors(withTarget: cancelled)
    spin(x, seconds: 0.06)
    spin(y, seconds: 0.06)
    r.record("cancelled_target", cancelled.calls)
    r.record("other_target", kept.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: kept)
}
