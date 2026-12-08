// SPDX-License-Identifier: Apache-2.0
// K11: NSDate values of different intervals in a Set.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k11_nsdate_eq_set_other(_ r: Recorder) {
    let s: Set<NSDate> = [NSDate(timeIntervalSinceReferenceDate: 1), NSDate(timeIntervalSinceReferenceDate: 2)]
    r.record("count", s.count)
}
