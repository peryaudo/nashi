// SPDX-License-Identifier: Apache-2.0
// F4: timeInterval of repeating timers made with init(fire:interval:repeats:block:) and the
// intervals 0, -1, 0.00001, 0.0001, 0.5, and 1e10.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f4_interval_init_fire(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    var values: [Double] = []
    for interval in [0, -1, 0.00001, 0.0001, 0.5, 1e10] {
        let timer = Timer(fire: date, interval: interval, repeats: true) { _ in }
        values.append(timer.timeInterval)
        timer.invalidate()
    }
    r.record("timeInterval", values)
}
