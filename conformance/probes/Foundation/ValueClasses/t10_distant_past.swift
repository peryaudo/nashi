// SPDX-License-Identifier: Apache-2.0
// T10: distantPast: the interval, below 0, two reads equal, equal to Date.distantPast.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t10_distant_past(_ r: Recorder) {
    let v = NSDate.distantPast.timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("below_zero", v < 0)
    r.record("reads_equal", NSDate.distantPast == NSDate.distantPast)
    r.record("equals_date", NSDate.distantPast == Date.distantPast)
}
