// SPDX-License-Identifier: Apache-2.0
// T4: addingTimeInterval(-10) on the date 5: the interval of the result, the receiver unchanged.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_adding_minus_10_5(_ r: Recorder) {
    let d = NSDate(timeIntervalSinceReferenceDate: 5)
    let x: Any = d.addingTimeInterval(-10)
    let v = (x as? NSDate)?.timeIntervalSinceReferenceDate ?? (x as? Date)?.timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == 5 + -10)
    r.record("receiver", d.timeIntervalSinceReferenceDate)
}
