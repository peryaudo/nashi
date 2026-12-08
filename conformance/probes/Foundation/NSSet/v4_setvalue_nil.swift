// SPDX-License-Identifier: Apache-2.0
// V4: setValue(nil, forKey: k) on a set of two NSMutableDictionaries: whether each lacks k.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSSet_v4_setvalue_nil(_ r: Recorder) {
    let a = NSMutableDictionary()
    a.setObject(num(1), forKey: str("k"))
    let b = NSMutableDictionary()
    b.setObject(num(2), forKey: str("k"))
    let s = NSSet(array: [a, b])
    s.setValue(nil, forKey: "k")
    r.record("lacks", [a.object(forKey: "k") == nil, b.object(forKey: "k") == nil])
}
