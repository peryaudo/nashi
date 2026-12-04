// SPDX-License-Identifier: Apache-2.0
// M4: setDictionary(_:) with an empty dictionary: the count.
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

func probe_Foundation_NSDictionary_m4_setDictionary_empty(_ r: Recorder) {
    let m = mutable([("a", num(1))])
    m.setDictionary([:])
    r.record("count", m.count)
}
