// SPDX-License-Identifier: Apache-2.0
// M3: addEntries(from:) where both dictionaries hold a key: the keys, sorted, and each value.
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

/// The keys of a dictionary that are strings, sorted.
private func sortedKeys(_ d: NSDictionary) -> [String] {
    d.allKeys.compactMap { $0 as? String }.sorted()
}

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m3_addEntries_overlap_other(_ r: Recorder) {
    let m = mutable([("p", num(1)), ("q", num(2)), ("r", num(3))])
    m.addEntries(from: native([("r", num(-3)), ("p", num(-1)), ("s", num(4))]) as! [AnyHashable: Any])
    let keys = sortedKeys(m)
    r.record("keys", keys)
    r.record("values", keys.map { int(m.object(forKey: str($0))) })
}
