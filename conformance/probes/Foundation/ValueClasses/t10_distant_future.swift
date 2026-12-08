// SPDX-License-Identifier: Apache-2.0
// T10: distantFuture: the interval, above 0, two reads equal, equal to Date.distantFuture.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t10_distant_future(_ r: Recorder) {
    let v = NSDate.distantFuture.timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("above_zero", v > 0)
    r.record("reads_equal", NSDate.distantFuture == NSDate.distantFuture)
    r.record("equals_date", NSDate.distantFuture == Date.distantFuture)
}
