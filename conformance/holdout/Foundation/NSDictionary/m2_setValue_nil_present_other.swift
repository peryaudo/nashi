// SPDX-License-Identifier: Apache-2.0
// M2: setValue(nil, forKey:) for a key that is there: the count and whether the key is gone.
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

func probe_Foundation_NSDictionary_m2_setValue_nil_present_other(_ r: Recorder) {
    let m = mutable([("x", num(1)), ("y", num(2)), ("w", num(3))])
    m.setValue(nil, forKey: "w")
    r.record("count", m.count)
    r.record("gone", m.object(forKey: str("w")) == nil)
}
