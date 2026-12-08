// SPDX-License-Identifier: Apache-2.0
// T2: NSDate(timeIntervalSinceReferenceDate: -.infinity): the property's isNaN, isInfinite and sign. May end the process; alone.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t2_nonfinite_minus_infinity(_ r: Recorder) {
    let v = NSDate(timeIntervalSinceReferenceDate: -.infinity).timeIntervalSinceReferenceDate
    r.record("is_nan", v.isNaN)
    r.record("is_infinite", v.isInfinite)
    r.record("is_negative", v < 0)
}
