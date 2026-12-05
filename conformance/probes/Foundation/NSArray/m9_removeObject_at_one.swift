// SPDX-License-Identifier: Apache-2.0
// M9: removeObject(at: 0) on one element.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_m9_removeObject_at_one(_ r: Recorder) {
    let m = mstrs(["a"])
    m.removeObject(at: 0)
    r.record("count", m.count)
}
