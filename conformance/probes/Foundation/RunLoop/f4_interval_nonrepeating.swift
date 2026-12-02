// SPDX-License-Identifier: Apache-2.0
// F4: timeInterval of nonrepeating timers made with the intervals 0 and -1, by an initializer with
// an interval and by one with a date.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f4_interval_nonrepeating(_ r: Recorder) {
    var values: [Double] = []
    for interval in [0.0, -1] {
        let a = Timer(timeInterval: interval, repeats: false) { _ in }
        let b = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: interval, repeats: false) { _ in }
        values.append(a.timeInterval)
        values.append(b.timeInterval)
        a.invalidate()
        b.invalidate()
    }
    r.record("timeInterval", values)
}
