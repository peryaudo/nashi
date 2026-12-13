// SPDX-License-Identifier: Apache-2.0
// the sliced path starts at 0 again.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_subscript_bounds_zero_based(_ r: Recorder) {
    let p: IndexPath = [1, 2, 3, 4]
    let s = p[1..<3]
    r.record("start", s.startIndex)
    r.record("end", s.endIndex)
    r.record("first", s[0])
    r.record("count", s.count)
}
