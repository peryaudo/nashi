// SPDX-License-Identifier: Apache-2.0
// Q4: copy() of an NSMutableDictionary: whether it is the same object, and whether it is an NSMutableDictionary.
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

func probe_Foundation_NSDictionary_q4_copy_mutable_identity_class(_ r: Recorder) {
    let m = mutable([("a", num(1))])
    let c = m.copy() as AnyObject
    r.record("identical", c === m)
    r.record("is_mutable", c.isKind(of: NSMutableDictionary.self))
}
