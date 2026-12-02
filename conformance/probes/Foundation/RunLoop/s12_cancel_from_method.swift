// SPDX-License-Identifier: Apache-2.0
// S12: a performed method with the order 0 cancels a message of the same target scheduled for the
// same mode with the order 1 and not yet sent: whether the second is still sent.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var log: [String] = []
    @objc func first(_ argument: Any?) {
        log.append("first")
        RunLoop.current.cancelPerform(#selector(Target.second(_:)), target: self, argument: nil)
    }
    @objc func second(_ argument: Any?) { log.append("second") }
}

func probe_Foundation_RunLoop_s12_cancel_from_method(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s12_cancel_from_method.A")
    let target = Target()
    RunLoop.current.perform(#selector(Target.first(_:)), target: target, argument: nil, order: 0, modes: [mode])
    RunLoop.current.perform(#selector(Target.second(_:)), target: target, argument: nil, order: 1, modes: [mode])
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.15)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("log", target.log)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
