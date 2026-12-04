// SPDX-License-Identifier: Apache-2.0
// Q4: copy() of an NSMutableDictionary: its count after the original gets another entry.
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

func probe_Foundation_NSDictionary_q4_copy_mutable_independent(_ r: Recorder) {
    let m = mutable([("a", num(1))])
    let c = m.copy() as! NSDictionary
    m.setObject(num(2), forKey: str("b"))
    r.record("count", c.count)
}
