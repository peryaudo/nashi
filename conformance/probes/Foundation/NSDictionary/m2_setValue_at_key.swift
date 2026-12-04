// SPDX-License-Identifier: Apache-2.0
// M2: setValue(_:forKey: "@x"): whether the value is found under "@x" with object(forKey:), and the count.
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

func probe_Foundation_NSDictionary_m2_setValue_at_key(_ r: Recorder) {
    let m = mutable([("a", num(1))])
    m.setValue(num(5), forKey: "@x")
    r.record("found", int(m.object(forKey: str("@x"))))
    r.record("count", m.count)
}
