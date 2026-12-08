// SPDX-License-Identifier: Apache-2.0
// T4: addingTimeInterval(0) on the date 42: the interval of the result, the receiver unchanged.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_adding_0_42(_ r: Recorder) {
    let d = NSDate(timeIntervalSinceReferenceDate: 42)
    let x: Any = d.addingTimeInterval(0)
    let v = (x as? NSDate)?.timeIntervalSinceReferenceDate ?? (x as? Date)?.timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == 42 + 0)
    r.record("receiver", d.timeIntervalSinceReferenceDate)
}
