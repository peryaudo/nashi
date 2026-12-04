// SPDX-License-Identifier: Apache-2.0
// Q3: whether the hash of a mutable dictionary of two entries changes when it gets a third.
import Foundation
import ProbeKit

/// A mutable dictionary filled with setObject(_:forKey:) from NSString keys, in the order given.
private func mutable(_ pairs: [(String, Any)]) -> NSMutableDictionary {
    let m = NSMutableDictionary()
    for (k, v) in pairs { m.setObject(v, forKey: NSString(string: k)) }
    return m
}

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_q3_hash_after_mutation_other(_ r: Recorder) {
    let m = mutable([("p", str("q")), ("r", str("s"))])
    let before = m.hash
    m.setObject(str("u"), forKey: str("t"))
    r.record("changed", m.hash != before)
}
