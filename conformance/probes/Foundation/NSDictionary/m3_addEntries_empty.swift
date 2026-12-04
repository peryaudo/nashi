// SPDX-License-Identifier: Apache-2.0
// M3: addEntries(from:) with an empty dictionary: the keys, sorted.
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

func probe_Foundation_NSDictionary_m3_addEntries_empty(_ r: Recorder) {
    let m = mutable([("a", num(1)), ("b", num(2))])
    m.addEntries(from: [:])
    r.record("keys", sortedKeys(m))
}
