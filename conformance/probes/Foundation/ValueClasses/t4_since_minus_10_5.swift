// SPDX-License-Identifier: Apache-2.0
// T4: init(timeInterval: -10, since: the date 5): the interval.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_since_minus_10_5(_ r: Recorder) {
    let v = NSDate(timeInterval: -10, since: Date(timeIntervalSinceReferenceDate: 5)).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == 5 + -10)
}
