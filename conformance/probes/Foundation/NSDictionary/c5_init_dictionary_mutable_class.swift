// SPDX-License-Identifier: Apache-2.0
// C5: NSMutableDictionary(dictionary:) of an NSMutableDictionary of two entries: class, identity, count after the source changes.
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

func probe_Foundation_NSDictionary_c5_init_dictionary_mutable_class(_ r: Recorder) {
    let source = mutable([("a", num(1)), ("b", num(2))])
    let made = NSMutableDictionary(dictionary: source)
    r.record("is_mutable", made.isKind(of: NSMutableDictionary.self))
    r.record("is_source", made === source)
    source.setObject(num(3), forKey: str("c"))
    r.record("count_after", made.count)
}
