// SPDX-License-Identifier: Apache-2.0
// V4: setValue(7, forKey: k) on a set of two NSMutableDictionaries: the value of k in each.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_v4_setvalue_seven(_ r: Recorder) {
    let a = NSMutableDictionary()
    let b = NSMutableDictionary()
    b.setObject(num(1), forKey: str("k"))
    let s = NSSet(array: [a, b])
    s.setValue(7, forKey: "k")
    r.record("values", [(a.object(forKey: "k") as? NSNumber)?.intValue, (b.object(forKey: "k") as? NSNumber)?.intValue])
}
