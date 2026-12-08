// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with two NSNumber(value: Double.nan): count (1 when equal as members, 2 when not).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c4_two_nan(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: Double.nan), NSNumber(value: Double.nan)])
    r.record("count", s.count)
}
