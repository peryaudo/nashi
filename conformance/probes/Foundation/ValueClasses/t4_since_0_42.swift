// SPDX-License-Identifier: Apache-2.0
// T4: init(timeInterval: 0, since: the date 42): the interval.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_since_0_42(_ r: Recorder) {
    let v = NSDate(timeInterval: 0, since: Date(timeIntervalSinceReferenceDate: 42)).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == 42 + 0)
}
