// SPDX-License-Identifier: Apache-2.0
// M10: removeObjects(at:) with every index.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_m10_removeObjects_at_all(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    m.removeObjects(at: IndexSet(integersIn: 0..<3))
    r.record("count", m.count)
}
