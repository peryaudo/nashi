// SPDX-License-Identifier: Apache-2.0
// E7: a key enumerator of an NSMutableDictionary taken, an entry added, then nextObject() until nil: the count returned. May end the process.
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

func probe_Foundation_NSDictionary_e7_enumerator_after_mutation(_ r: Recorder) {
    let m = mutable([("a", num(1)), ("b", num(2)), ("c", num(3))])
    let e = m.keyEnumerator()
    m.setObject(num(4), forKey: str("d"))
    var n = 0
    while e.nextObject() != nil { n += 1 }
    r.record("returned", n)
}
