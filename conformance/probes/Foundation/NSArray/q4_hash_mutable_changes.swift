// SPDX-License-Identifier: Apache-2.0
// Q4: whether the hash of an NSMutableArray changes when an element is added.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_q4_hash_mutable_changes(_ r: Recorder) {
    let m = mstrs(["a", "b"])
    let before = m.hash
    m.add("c")
    r.record("changed", m.hash != before)
}
