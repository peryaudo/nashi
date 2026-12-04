// SPDX-License-Identifier: Apache-2.0
// M4: setDictionary(_:) with the receiver's own contents: the count and the values.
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

func probe_Foundation_NSDictionary_m4_setDictionary_self(_ r: Recorder) {
    let m = mutable([("a", num(1)), ("b", num(2))])
    m.setDictionary(m as! [AnyHashable: Any])
    r.record("count", m.count)
    r.record("values", ["a", "b"].map { int(m.object(forKey: str($0))) })
}
