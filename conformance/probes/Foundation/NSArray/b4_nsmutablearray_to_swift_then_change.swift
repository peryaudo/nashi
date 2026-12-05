// SPDX-License-Identifier: Apache-2.0
// B4: an NSMutableArray of three cast to [Any], then given a fourth element: the Swift array's count.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_b4_nsmutablearray_to_swift_then_change(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    let s = m as! [Any]
    m.add("d")
    r.record("count", s.count)
}
