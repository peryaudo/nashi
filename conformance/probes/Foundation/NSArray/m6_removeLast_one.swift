// SPDX-License-Identifier: Apache-2.0
// M6: removeLastObject() on one element.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_m6_removeLast_one(_ r: Recorder) {
    let m = mstrs(["a"])
    m.removeLastObject()
    r.record("count", m.count)
}
