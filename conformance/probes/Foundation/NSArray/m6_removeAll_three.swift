// SPDX-License-Identifier: Apache-2.0
// M6: removeAllObjects() on three elements: count and firstObject.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_m6_removeAll_three(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    m.removeAllObjects()
    r.record("count", m.count)
    r.record("first_is_nil", m.firstObject == nil)
}
