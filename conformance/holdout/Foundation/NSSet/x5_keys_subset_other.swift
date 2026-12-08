// SPDX-License-Identifier: Apache-2.0
// X5: NSSet(array: d.allKeys) of two keys isSubset(of:) a Swift set of three including them.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_x5_keys_subset_other(_ r: Recorder) {
    let d = NSDictionary(objects: [num(1), num(2)], forKeys: [str("m"), str("n")])
    let s = NSSet(array: d.allKeys)
    r.record("subset", s.isSubset(of: ["m", "n", "o"]))
}
