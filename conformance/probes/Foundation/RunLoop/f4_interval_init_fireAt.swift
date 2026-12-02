// SPDX-License-Identifier: Apache-2.0
// F4: timeInterval of repeating timers made with
// init(fireAt:interval:target:selector:userInfo:repeats:) and the intervals 0, -1, 0.00001,
// 0.0001, 0.5, and 1e10.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f4_interval_init_fireAt(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let target = Target()
    var values: [Double] = []
    for interval in [0, -1, 0.00001, 0.0001, 0.5, 1e10] {
        let timer = Timer(fireAt: date, interval: interval, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
        values.append(timer.timeInterval)
        timer.invalidate()
    }
    r.record("timeInterval", values)
}
