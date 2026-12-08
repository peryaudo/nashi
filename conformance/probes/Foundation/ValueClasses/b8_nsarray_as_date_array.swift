// SPDX-License-Identifier: Apache-2.0
// B8: NSArray(object: nsdate) as? [Date]: non-nil, with the interval.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_b8_nsarray_as_date_array(_ r: Recorder) {
    let a = NSArray(object: NSDate(timeIntervalSinceReferenceDate: 6))
    let v = a as? [Date]
    r.record("non_nil", v != nil)
    r.record("values", v.map { $0.map { $0.timeIntervalSinceReferenceDate } })
}
