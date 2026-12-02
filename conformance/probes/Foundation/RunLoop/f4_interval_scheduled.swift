// SPDX-License-Identifier: Apache-2.0
// F4: timeInterval of repeating timers made with the two scheduledTimer methods and the intervals
// 0, -1, 0.00001, and 0.5. Each is invalidated before the probe runs the loop.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f4_interval_scheduled(_ r: Recorder) {
    let target = Target()
    var block: [Double] = []
    var selector: [Double] = []
    for interval in [0, -1, 0.00001, 0.5] {
        let a = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in }
        block.append(a.timeInterval)
        a.invalidate()
        let b = Timer.scheduledTimer(timeInterval: interval, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
        selector.append(b.timeInterval)
        b.invalidate()
    }
    r.record("block", block)
    r.record("selector", selector)
}
