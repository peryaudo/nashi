// SPDX-License-Identifier: Apache-2.0
// T3: timeIntervalSince1970 of the dates of T1 against the interval plus the constant.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t3_since_1970_of_t1(_ r: Recorder) {
    let ts: [Double] = [0, 1, -1, 0.5, 1e-9, 700000000.123456, -63114076800, 1e15]
    r.record("exact", ts.map { NSDate(timeIntervalSinceReferenceDate: $0).timeIntervalSince1970 == $0 + NSTimeIntervalSince1970 })
    r.record("values", ts.map { NSDate(timeIntervalSinceReferenceDate: $0).timeIntervalSince1970 })
}
