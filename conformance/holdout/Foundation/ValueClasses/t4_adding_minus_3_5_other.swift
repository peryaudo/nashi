// SPDX-License-Identifier: Apache-2.0
// T4: addingTimeInterval(-3.5) on the date -100: the interval of the result, the receiver unchanged.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_adding_minus_3_5_other(_ r: Recorder) {
    let d = NSDate(timeIntervalSinceReferenceDate: -100)
    let x: Any = d.addingTimeInterval(-3.5)
    let v = (x as? NSDate)?.timeIntervalSinceReferenceDate ?? (x as? Date)?.timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == -100 + -3.5)
    r.record("receiver", d.timeIntervalSinceReferenceDate)
}
