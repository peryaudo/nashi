// SPDX-License-Identifier: Apache-2.0
// C8: NSArray(array:) from a mutable array: whether mutable, and whether as? NSMutableArray is nil.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_c8_immutable_from_mutable(_ r: Recorder) {
    let a = NSArray(array: mstrs(["a", "b"]) as! [Any])
    r.record("mutable", a.isKind(of: NSMutableArray.self))
    r.record("cast_is_nil", (a as? NSMutableArray) == nil)
}
