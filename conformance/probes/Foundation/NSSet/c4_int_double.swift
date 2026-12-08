// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with NSNumber(value: 1) and NSNumber(value: 1.0): count (1 when equal as members, 2 when not).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c4_int_double(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1), NSNumber(value: 1.0)])
    r.record("count", s.count)
}
