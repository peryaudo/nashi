// SPDX-License-Identifier: Apache-2.0
// A3: the order of allKeys after "b" is removed and set again.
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

func probe_Foundation_NSDictionary_a3_mutable_order_after_reinsert(_ r: Recorder) {
    let m = mutable([("a", num(1)), ("b", num(2)), ("c", num(3)), ("d", num(4)), ("e", num(5))])
    m.removeObject(forKey: str("b"))
    m.setObject(num(2), forKey: str("b"))
    r.record("order", m.allKeys.map { ($0 as? String) ?? "?" })
}
