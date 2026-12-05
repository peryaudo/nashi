// SPDX-License-Identifier: Apache-2.0
// X3: an array as a value of an NSDictionary read back: the very array.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// Whether an element is the very object given.
private func same(_ x: Any?, _ y: AnyObject) -> Bool { (x as AnyObject?) === y }

func probe_Foundation_NSArray_x3_in_dictionary(_ r: Recorder) {
    let a = strs(["a"])
    let d = NSDictionary(object: a, forKey: NSString(string: "k"))
    r.record("identical", same(d.object(forKey: "k"), a))
}
