// SPDX-License-Identifier: Apache-2.0
// T4: init(timeInterval: 0.25, since: the date 1e9): the interval.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t4_since_0_25_1e9(_ r: Recorder) {
    let v = NSDate(timeInterval: 0.25, since: Date(timeIntervalSinceReferenceDate: 1e9)).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("exact", v == 1e9 + 0.25)
}
