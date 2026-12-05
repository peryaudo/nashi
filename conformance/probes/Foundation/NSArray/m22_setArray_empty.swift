// SPDX-License-Identifier: Apache-2.0
// M22: setArray([]): the count.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_m22_setArray_empty(_ r: Recorder) {
    let m = mstrs(["a", "b"])
    m.setArray([])
    r.record("count", m.count)
}
