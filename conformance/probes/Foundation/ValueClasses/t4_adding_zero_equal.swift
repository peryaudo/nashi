// SPDX-License-Identifier: Apache-2.0
// T4: addingTimeInterval(0) on a date: equal to the receiver by isEqual(_:).
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_adding_zero_equal(_ r: Recorder) {
    let d = NSDate(timeIntervalSinceReferenceDate: 77.5)
    let x: Any = d.addingTimeInterval(0)
    r.record("equal", d.isEqual(x))
}
