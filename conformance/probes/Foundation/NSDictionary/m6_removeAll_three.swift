// SPDX-License-Identifier: Apache-2.0
// M6: removeAllObjects() on three entries: the count.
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

func probe_Foundation_NSDictionary_m6_removeAll_three(_ r: Recorder) {
    let m = mutable([("a", num(1)), ("b", num(2)), ("c", num(3))])
    m.removeAllObjects()
    r.record("count", m.count)
}
