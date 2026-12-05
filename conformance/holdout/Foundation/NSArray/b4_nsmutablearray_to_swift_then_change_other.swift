// SPDX-License-Identifier: Apache-2.0
// B4: an NSMutableArray of two cast to [Any], then emptied: the Swift array's count.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_b4_nsmutablearray_to_swift_then_change_other(_ r: Recorder) {
    let m = mstrs(["p", "q"])
    let s = m as! [Any]
    m.removeAllObjects()
    r.record("count", s.count)
}
