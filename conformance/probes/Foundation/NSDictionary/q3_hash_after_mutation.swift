// SPDX-License-Identifier: Apache-2.0
// Q3: whether the hash of a mutable dictionary changes when it gets a second entry.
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

func probe_Foundation_NSDictionary_q3_hash_after_mutation(_ r: Recorder) {
    let m = mutable([("a", num(1))])
    let before = m.hash
    m.setObject(num(2), forKey: str("b"))
    r.record("changed", m.hash != before)
}
