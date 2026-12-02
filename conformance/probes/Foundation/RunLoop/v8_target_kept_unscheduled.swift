// SPDX-License-Identifier: Apache-2.0
// V8: the target of a valid timer in no loop is kept alive by the timer after the probe dropped its
// reference, and released after invalidate().
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_v8_target_kept_unscheduled(_ r: Recorder) {
    weak var weakTarget: Target?
    var timer: Timer?
    autoreleasepool {
        let target = Target()
        weakTarget = target
        timer = Timer(timeInterval: 5, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    }
    r.record("alive_while_valid", weakTarget != nil)
    autoreleasepool {
        timer?.invalidate()
    }
    r.record("alive_after_invalidate", weakTarget != nil)
    timer = nil
}
