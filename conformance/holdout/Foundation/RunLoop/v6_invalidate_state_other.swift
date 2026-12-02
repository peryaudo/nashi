// SPDX-License-Identifier: Apache-2.0
// V6 with other inputs: isValid of a timer made with scheduledTimer and a selector is false right
// after invalidate(), and a second invalidate() leaves it so.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_v6_invalidate_state_other(_ r: Recorder) {
    let target = Target()
    let timer = Timer.scheduledTimer(timeInterval: 45, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    r.record("before", timer.isValid)
    timer.invalidate()
    r.record("after_first", timer.isValid)
    timer.invalidate()
    r.record("after_second", timer.isValid)
}
