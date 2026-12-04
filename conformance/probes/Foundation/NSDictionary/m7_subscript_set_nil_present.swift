// SPDX-License-Identifier: Apache-2.0
// M7: the Any subscript of NSMutableDictionary set to nil on a key that is there: the count and whether the key is gone.
import Foundation
import ProbeKit

/// A mutable dictionary filled with setObject(_:forKey:) from NSString keys, in the order given.
private func mutable(_ pairs: [(String, Any)]) -> NSMutableDictionary {
    let m = NSMutableDictionary()
    for (k, v) in pairs { m.setObject(v, forKey: NSString(string: k)) }
    return m
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m7_subscript_set_nil_present(_ r: Recorder) {
    let m = mutable([("a", num(1)), ("b", num(2))])
    let key: Any = str("a")
    m[key] = nil
    r.record("count", m.count)
    r.record("gone", m.object(forKey: str("a")) == nil)
}
