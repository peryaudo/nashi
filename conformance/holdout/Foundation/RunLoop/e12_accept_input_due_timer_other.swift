// SPDX-License-Identifier: Apache-2.0
// E12 (E5) with other inputs: acceptInput(forMode:before:) on a mode holding only a nonrepeating
// timer made with a selector and a past date, limit 0.45 seconds ahead: the firings and (margin)
// whether the call came back before the limit.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var fired = 0
    @objc func fired(_ timer: Timer) { fired += 1 }
}

func probe_Foundation_RunLoop_e12_accept_input_due_timer_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e12_accept_input_due_timer_other.Z")
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 900), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    RunLoop.current.add(timer, forMode: mode)
    let limit = Date().addingTimeInterval(0.45)
    RunLoop.current.acceptInput(forMode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("fired", target.fired)
    timer.invalidate()
}
