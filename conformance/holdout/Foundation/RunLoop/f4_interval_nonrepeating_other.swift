// SPDX-License-Identifier: Apache-2.0
// F4 with other inputs: timeInterval of nonrepeating timers made with the selector forms and the
// intervals -10, 0.00001, and 3.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func fired(_ timer: Timer) {}
}

func probe_Foundation_RunLoop_f4_interval_nonrepeating_other(_ r: Recorder) {
    let target = Target()
    var values: [Double] = []
    for interval in [-10, 0.00001, 3] {
        let a = Timer(timeInterval: interval, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
        let b = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 3_600_000_000), interval: interval, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
        values.append(a.timeInterval)
        values.append(b.timeInterval)
        a.invalidate()
        b.invalidate()
    }
    r.record("timeInterval", values)
}
