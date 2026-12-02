// SPDX-License-Identifier: Apache-2.0
// F4 with other intervals: timeInterval of repeating timers made with
// init(timeInterval:repeats:block:) and the intervals -0.5, -1e9, 0.00005, 2, and 1e6.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_f4_interval_init_block_other(_ r: Recorder) {
    var values: [Double] = []
    for interval in [-0.5, -1e9, 0.00005, 2, 1e6] {
        let timer = Timer(timeInterval: interval, repeats: true) { _ in }
        values.append(timer.timeInterval)
        timer.invalidate()
    }
    r.record("timeInterval", values)
}
