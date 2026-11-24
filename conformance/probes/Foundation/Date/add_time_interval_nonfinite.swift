// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_add_time_interval_nonfinite(_ r: Recorder) {
    var endless = Date(timeIntervalSinceReferenceDate: 100)
    endless.addTimeInterval(.infinity)
    r.record("infinity", endless.timeIntervalSinceReferenceDate)
    endless.addTimeInterval(-.infinity)
    r.record("infinityThenNegativeInfinity", endless.timeIntervalSinceReferenceDate)
    var undefined = Date(timeIntervalSinceReferenceDate: 100)
    undefined.addTimeInterval(.nan)
    r.record("nan", undefined.timeIntervalSinceReferenceDate)
}
