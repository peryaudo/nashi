// SPDX-License-Identifier: Apache-2.0
// K4: calls of run(mode:before:), limitDate(forMode:), and the two scheduledTimer methods build as
// statements that do not use the result. The two timers are due in about 31 years and their
// methods do nothing, so they never act on a later probe.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_k4_discarded_results(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.k4_discarded_results.A")
    RunLoop.current.run(mode: mode, before: Date.distantPast)
    RunLoop.current.limitDate(forMode: mode)
    Timer.scheduledTimer(withTimeInterval: 1e9, repeats: false) { _ in }
    Timer.scheduledTimer(timeInterval: 1e9, target: Target(), selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    r.record("compiled", true)
}
