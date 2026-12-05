// SPDX-License-Identifier: Apache-2.0
// G1: count of an NSMutableArray before and after one add(_:).
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_g1_count_mutable_add(_ r: Recorder) {
    let m = mstrs(["a", "b"])
    r.record("before", m.count)
    m.add("c")
    r.record("after", m.count)
}
