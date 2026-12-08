// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with NSNumber(value: 0.0) and NSNumber(value: -0.0): count (1 when equal as members, 2 when not).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c4_zero_negative_zero(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 0.0), NSNumber(value: -0.0)])
    r.record("count", s.count)
}
