// SPDX-License-Identifier: Apache-2.0
// G3: firstObject and lastObject of an NSMutableArray after removeAllObjects(): whether each is nil.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_g3_first_last_after_removeAll(_ r: Recorder) {
    let m = mstrs(["a", "b"])
    m.removeAllObjects()
    r.record("first_is_nil", m.firstObject == nil)
    r.record("last_is_nil", m.lastObject == nil)
}
