// SPDX-License-Identifier: Apache-2.0
// T6 with other inputs: a due timer made with a selector and added under RunLoop.Mode.common fires
// in a run of the default mode.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var fired = 0
    @objc func fired(_ timer: Timer) { fired += 1 }
}

func probe_Foundation_RunLoop_t6_common_in_default_other(_ r: Recorder) {
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 250), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    RunLoop.current.add(timer, forMode: RunLoop.Mode.common)
    ProbeRunLoop.run(until: { target.fired > 0 }, timeout: 0.3)
    r.record("fired", target.fired)
    timer.invalidate()
}
