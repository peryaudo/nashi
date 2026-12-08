// SPDX-License-Identifier: Apache-2.0
// X5: NSSet(array: d.allKeys) intersects(_:) a disjoint Swift set.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_x5_keys_intersects_disjoint(_ r: Recorder) {
    let d = NSDictionary(objects: [num(1), num(2), num(3)], forKeys: [str("a"), str("b"), str("c")])
    let s = NSSet(array: d.allKeys)
    r.record("intersects", s.intersects(["x", "y"]))
}
