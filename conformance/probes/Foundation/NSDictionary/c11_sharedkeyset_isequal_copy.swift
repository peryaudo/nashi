// SPDX-License-Identifier: Apache-2.0
// C11: a shared-key-set dictionary compared with an ordinary one of the same entries, and its copy().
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

func probe_Foundation_NSDictionary_c11_sharedkeyset_isequal_copy(_ r: Recorder) {
    let set = NSDictionary.sharedKeySet(forKeys: [str("a"), str("b")])
    let m = NSMutableDictionary(sharedKeySet: set)
    m.setObject(num(1), forKey: str("a"))
    m.setObject(num(2), forKey: str("z"))
    let ordinary = mutable([("a", num(1)), ("z", num(2))])
    r.record("equal_to_ordinary", m.isEqual(ordinary))
    let c = m.copy() as! NSDictionary
    r.record("copy_count", c.count)
    r.record("copy_equal", c.isEqual(ordinary))
}
