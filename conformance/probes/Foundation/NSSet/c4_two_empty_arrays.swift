// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with two empty NSArrays: count (1 when equal as members, 2 when not).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c4_two_empty_arrays(_ r: Recorder) {
    let s = NSSet(array: [NSArray(), NSArray(array: [])])
    r.record("count", s.count)
}
