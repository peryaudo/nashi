// SPDX-License-Identifier: Apache-2.0
// M5: removeObjects(forKeys:) with keys ["a", "x", "a"]: the keys left, sorted.
import Foundation
import ProbeKit

/// A mutable dictionary filled with setObject(_:forKey:) from NSString keys, in the order given.
private func mutable(_ pairs: [(String, Any)]) -> NSMutableDictionary {
    let m = NSMutableDictionary()
    for (k, v) in pairs { m.setObject(v, forKey: NSString(string: k)) }
    return m
}

/// The keys of a dictionary that are strings, sorted.
private func sortedKeys(_ d: NSDictionary) -> [String] {
    d.allKeys.compactMap { $0 as? String }.sorted()
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m5_removeObjects_keys(_ r: Recorder) {
    let m = mutable([("a", num(1)), ("b", num(2))])
    m.removeObjects(forKeys: [str("a"), str("x"), str("a")])
    r.record("keys", sortedKeys(m))
}
