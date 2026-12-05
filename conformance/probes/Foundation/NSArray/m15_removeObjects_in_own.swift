// SPDX-License-Identifier: Apache-2.0
// M15: removeObjects(in:) with the receiver's own contents taken as a Swift array.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_m15_removeObjects_in_own(_ r: Recorder) {
    let m = mstrs(["a", "b", "c", "a", "d"])
    m.removeObjects(in: m as! [Any])
    r.record("count", m.count)
}
