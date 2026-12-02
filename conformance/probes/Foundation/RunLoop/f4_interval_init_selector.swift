// SPDX-License-Identifier: Apache-2.0
// F4: timeInterval of repeating timers made with init(timeInterval:target:selector:userInfo:repeats:)
// and the intervals 0, -1, 0.00001, 0.0001, 0.5, and 1e10.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f4_interval_init_selector(_ r: Recorder) {
    let target = Target()
    var values: [Double] = []
    for interval in [0, -1, 0.00001, 0.0001, 0.5, 1e10] {
        let timer = Timer(timeInterval: interval, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
        values.append(timer.timeInterval)
        timer.invalidate()
    }
    r.record("timeInterval", values)
}
