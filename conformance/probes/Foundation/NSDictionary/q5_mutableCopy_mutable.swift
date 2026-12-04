// SPDX-License-Identifier: Apache-2.0
// Q5: mutableCopy() of an NSMutableDictionary: identity, class, and the original's count after the copy gets another entry.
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

func probe_Foundation_NSDictionary_q5_mutableCopy_mutable(_ r: Recorder) {
    let d: NSDictionary = mutable([("a", num(1))])
    let before = d.count
    let c = d.mutableCopy() as AnyObject
    r.record("identical", c === d)
    r.record("is_mutable", c.isKind(of: NSMutableDictionary.self))
    (c as? NSMutableDictionary)?.setObject(num(99), forKey: str("added"))
    r.record("original_count_change", d.count - before)
}
