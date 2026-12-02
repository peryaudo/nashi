// SPDX-License-Identifier: Apache-2.0
// S11: a message scheduled from inside a performed method, for the mode that is running: whether it
// is sent within the same call of run(mode:before:) (limit 0.2 seconds ahead).
import Foundation
import ProbeKit

private final class Target: NSObject {
    var log: [String] = []
    var mode = RunLoop.Mode("unset")
    @objc func first(_ argument: Any?) {
        log.append("first")
        RunLoop.current.perform(#selector(Target.second(_:)), target: self, argument: nil, order: 0, modes: [mode])
    }
    @objc func second(_ argument: Any?) { log.append("second") }
}

func probe_Foundation_RunLoop_s11_schedule_from_method(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s11_schedule_from_method.A")
    let target = Target()
    target.mode = mode
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    RunLoop.current.perform(#selector(Target.first(_:)), target: target, argument: nil, order: 0, modes: [mode])
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.2))
    target.log.append("returned")
    let end = Date().addingTimeInterval(0.2)
    while !target.log.contains("second") && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("log", target.log)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
