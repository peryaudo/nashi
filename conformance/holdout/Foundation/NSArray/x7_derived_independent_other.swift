// SPDX-License-Identifier: Apache-2.0
// X7: subarray, adding and objects(at:) of an NSMutableArray of four, kept, after the receiver gets two more elements: the three counts and the receiver's.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_x7_derived_independent_other(_ r: Recorder) {
    let m = mstrs(["p", "q", "r", "s"])
    let sub = m.subarray(with: NSRange(location: 1, length: 3))
    let added = m.adding("t")
    let picked = m.objects(at: IndexSet([3]))
    m.add("u")
    m.add("v")
    r.record("counts", [sub.count, added.count, picked.count])
    r.record("receiver", m.count)
}
