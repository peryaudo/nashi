// SPDX-License-Identifier: Apache-2.0
// T4: init(timeInterval: -3.5, since: the date -100): the interval.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_since_minus_3_5_other(_ r: Recorder) {
    let v = NSDate(timeInterval: -3.5, since: Date(timeIntervalSinceReferenceDate: -100)).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == -100 + -3.5)
}
