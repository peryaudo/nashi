// SPDX-License-Identifier: Apache-2.0
// X7: subarray, adding and objects(at:) of an NSMutableArray, kept, after the receiver is emptied: the three counts and the receiver's.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_x7_derived_independent(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    let sub = m.subarray(with: NSRange(location: 0, length: 2))
    let added = m.adding("d")
    let picked = m.objects(at: IndexSet([0, 2]))
    m.removeAllObjects()
    r.record("counts", [sub.count, added.count, picked.count])
    r.record("receiver", m.count)
}
