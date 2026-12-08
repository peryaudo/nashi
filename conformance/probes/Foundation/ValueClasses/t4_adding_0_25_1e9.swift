// SPDX-License-Identifier: Apache-2.0
// T4: addingTimeInterval(0.25) on the date 1e9: the interval of the result, the receiver unchanged.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_adding_0_25_1e9(_ r: Recorder) {
    let d = NSDate(timeIntervalSinceReferenceDate: 1e9)
    let x: Any = d.addingTimeInterval(0.25)
    let v = (x as? NSDate)?.timeIntervalSinceReferenceDate ?? (x as? Date)?.timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == 1e9 + 0.25)
    r.record("receiver", d.timeIntervalSinceReferenceDate)
}
