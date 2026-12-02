// SPDX-License-Identifier: Apache-2.0
// E5 with other inputs: a mode holding one nonrepeating timer made with a target and a selector and
// a past date, run with a limit 0.45 seconds ahead: the result, the firings, and (margin) whether
// the call came back before the limit.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var fired = 0
    @objc func fired(_ timer: Timer) { fired += 1 }
}

func probe_Foundation_RunLoop_e5_due_timer_only_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e5_due_timer_only_other.Z")
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 500), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    RunLoop.current.add(timer, forMode: mode)
    let limit = Date().addingTimeInterval(0.45)
    let result = RunLoop.current.run(mode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("result", result)
    r.record("fired", target.fired)
    timer.invalidate()
}
