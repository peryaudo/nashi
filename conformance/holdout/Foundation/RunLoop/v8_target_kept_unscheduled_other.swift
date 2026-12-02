// SPDX-License-Identifier: Apache-2.0
// V8 with other inputs: the target of a valid nonrepeating timer in no loop made with
// init(fireAt:...) is kept alive by the timer after the probe dropped its reference, and released
// after invalidate().
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_v8_target_kept_unscheduled_other(_ r: Recorder) {
    weak var weakTarget: Target?
    var timer: Timer?
    autoreleasepool {
        let target = Target()
        weakTarget = target
        timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 3_500_000_000), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    }
    r.record("alive_while_valid", weakTarget != nil)
    autoreleasepool {
        timer?.invalidate()
    }
    r.record("alive_after_invalidate", weakTarget != nil)
    timer = nil
}
