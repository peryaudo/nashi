// SPDX-License-Identifier: Apache-2.0
// B4: an NSMutableDictionary cast as! [String: Int], then a value replaced and an entry added: the Swift count and value.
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

func probe_Foundation_NSDictionary_b4_mutable_source_change(_ r: Recorder) {
    let m = mutable([("a", num(1)), ("b", num(2))])
    let swift = m as! [String: Int]
    m.setObject(num(50), forKey: str("a"))
    m.setObject(num(60), forKey: str("added"))
    r.record("count", swift.count)
    r.record("value", swift["a"])
}
