// SPDX-License-Identifier: Apache-2.0
// X1: an NSMutableArray to which s.allObjects is added: the count.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_x1_mutable_array_add(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    let m = NSMutableArray(array: [str("z")])
    m.addObjects(from: s.allObjects)
    r.record("count", m.count)
}
