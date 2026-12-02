// SPDX-License-Identifier: Apache-2.0
// V8: the user info of a valid timer in no loop is kept alive by the timer after the probe dropped
// its reference, and released after invalidate().
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

private final class Info: NSObject {}

func probe_Foundation_RunLoop_v8_user_info_kept(_ r: Recorder) {
    let target = Target()
    weak var weakInfo: Info?
    var timer: Timer?
    autoreleasepool {
        let info = Info()
        weakInfo = info
        timer = Timer(timeInterval: 5, target: target, selector: #selector(Target.fired(_:)), userInfo: info, repeats: true)
    }
    r.record("alive_while_valid", weakInfo != nil)
    autoreleasepool {
        timer?.invalidate()
    }
    r.record("alive_after_invalidate", weakInfo != nil)
    timer = nil
}
