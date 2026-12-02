// SPDX-License-Identifier: Apache-2.0
// F1: the state of timers made with the two scheduledTimer methods and the interval 5.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f1_state_scheduled(_ r: Recorder) {
    let target = Target()
    let info = NSObject()
    let block = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in }
    let selector = Timer.scheduledTimer(timeInterval: 5, target: target, selector: #selector(Target.fired(_:)), userInfo: info, repeats: false)
    r.record("isValid", [block.isValid, selector.isValid])
    r.record("timeInterval", [block.timeInterval, selector.timeInterval])
    r.record("tolerance", [block.tolerance, selector.tolerance])
    r.record("block_userInfo_is_nil", block.userInfo == nil)
    r.record("selector_userInfo_identical", (selector.userInfo as AnyObject?) === info)
    block.invalidate()
    selector.invalidate()
}
