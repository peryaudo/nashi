// SPDX-License-Identifier: Apache-2.0
// M2: setValue(nil, forKey:) for a key that is not there: the count.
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

func probe_Foundation_NSDictionary_m2_setValue_nil_absent(_ r: Recorder) {
    let m = mutable([("a", num(1)), ("b", num(2))])
    m.setValue(nil, forKey: "x")
    r.record("count", m.count)
}
