// SPDX-License-Identifier: Apache-2.0
// Q3: whether the hash of two equal dictionaries, one immutable and one mutable, is equal.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// A mutable dictionary filled with setObject(_:forKey:) from NSString keys, in the order given.
private func mutable(_ pairs: [(String, Any)]) -> NSMutableDictionary {
    let m = NSMutableDictionary()
    for (k, v) in pairs { m.setObject(v, forKey: NSString(string: k)) }
    return m
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_q3_hash_equal_dicts(_ r: Recorder) {
    let d = native([("a", num(1)), ("b", num(2))])
    let m = mutable([("a", num(1)), ("b", num(2))])
    r.record("equal", d.isEqual(m))
    r.record("same_hash", d.hash == m.hash)
}
