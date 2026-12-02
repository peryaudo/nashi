// SPDX-License-Identifier: Apache-2.0
// S7: cancelPerform(_:target:argument:) with another selector, another target, or another argument
// leaves the message scheduled: each of three messages is still sent.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls: [String] = []
    @objc func take(_ argument: Any?) { calls.append("take") }
    @objc func other(_ argument: Any?) { calls.append("other") }
}

func probe_Foundation_RunLoop_s7_cancel_mismatch(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s7_cancel_mismatch.A")
    let bySelector = Target()
    let byTarget = Target()
    let byArgument = Target()
    let stranger = Target()
    let argument = NSObject()
    let otherArgument = NSObject()
    let take = #selector(Target.take(_:))
    RunLoop.current.perform(take, target: bySelector, argument: argument, order: 0, modes: [mode])
    RunLoop.current.perform(take, target: byTarget, argument: argument, order: 0, modes: [mode])
    RunLoop.current.perform(take, target: byArgument, argument: argument, order: 0, modes: [mode])
    RunLoop.current.cancelPerform(#selector(Target.other(_:)), target: bySelector, argument: argument)
    RunLoop.current.cancelPerform(take, target: stranger, argument: argument)
    RunLoop.current.cancelPerform(take, target: byArgument, argument: otherArgument)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while (bySelector.calls.isEmpty || byTarget.calls.isEmpty || byArgument.calls.isEmpty) && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("other_selector", bySelector.calls)
    r.record("other_target", byTarget.calls)
    r.record("other_argument", byArgument.calls)
    r.record("stranger", stranger.calls)
    for t in [bySelector, byTarget, byArgument] { RunLoop.current.cancelPerformSelectors(withTarget: t) }
    keep.invalidate()
}
