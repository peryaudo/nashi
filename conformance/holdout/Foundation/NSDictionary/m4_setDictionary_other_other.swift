// SPDX-License-Identifier: Apache-2.0
// M4: setDictionary(_:) on two entries with two others, one key shared: the keys, sorted, and a value.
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

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m4_setDictionary_other_other(_ r: Recorder) {
    let m = mutable([("x", num(1)), ("y", num(2))])
    m.setDictionary(["y": 5, "z": 6])
    r.record("keys", sortedKeys(m))
    r.record("value", int(m.object(forKey: str("y"))))
}
