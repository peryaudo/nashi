// SPDX-License-Identifier: Apache-2.0
// C8: NSMutableArray(array:copyItems:) from an immutable array: whether mutable, and the count after add(_:).
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_c8_mutable_copyItems_from_immutable(_ r: Recorder) {
    let m = NSMutableArray(array: strs(["a", "b"]) as! [Any], copyItems: true)
    r.record("mutable", m.isKind(of: NSMutableArray.self))
    m.add("c")
    r.record("count", m.count)
}
