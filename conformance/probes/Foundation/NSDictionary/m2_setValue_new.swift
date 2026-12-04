// SPDX-License-Identifier: Apache-2.0
// M2: setValue(_:forKey:) with a value for a new key: the count and the value.
import Foundation
import ProbeKit

/// A mutable dictionary filled with setObject(_:forKey:) from NSString keys, in the order given.
private func mutable(_ pairs: [(String, Any)]) -> NSMutableDictionary {
    let m = NSMutableDictionary()
    for (k, v) in pairs { m.setObject(v, forKey: NSString(string: k)) }
    return m
}

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m2_setValue_new(_ r: Recorder) {
    let m = mutable([("a", num(1))])
    m.setValue(num(2), forKey: "b")
    r.record("count", m.count)
    r.record("value", int(m.object(forKey: str("b"))))
}
