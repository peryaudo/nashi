// SPDX-License-Identifier: Apache-2.0
// X5: NSSet(array: d.allKeys) isSubset(of:) a Swift set of four strings that includes them.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_x5_keys_subset(_ r: Recorder) {
    let d = NSDictionary(objects: [num(1), num(2), num(3)], forKeys: [str("a"), str("b"), str("c")])
    let s = NSSet(array: d.allKeys)
    r.record("subset", s.isSubset(of: ["a", "b", "c", "d"]))
}
