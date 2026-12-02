// SPDX-License-Identifier: Apache-2.0
// E7 with other inputs: a mode whose only timer, repeating and made with a selector, was invalidated
// after it was added: the results of two runs, each with a limit 0.05 seconds ahead.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_e7_invalidated_timer_mode_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e7_invalidated_timer_mode_other.Z")
    let target = Target()
    let timer = Timer(timeInterval: 40, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    RunLoop.current.add(timer, forMode: mode)
    timer.invalidate()
    r.record("first", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
    r.record("second", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
}
