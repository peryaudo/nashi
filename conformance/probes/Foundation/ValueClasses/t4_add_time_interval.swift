// SPDX-License-Identifier: Apache-2.0
// T4: the deprecated addTimeInterval(10) on the date 5: the interval of the result cast to NSDate.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_add_time_interval(_ r: Recorder) {
    let x = NSDate(timeIntervalSinceReferenceDate: 5).addTimeInterval(10)
    r.record("value", (x as? NSDate)?.timeIntervalSinceReferenceDate)
}
