// SPDX-License-Identifier: Apache-2.0
// M1: setObject(_:forKey:) for a new key, then for the same key with another value: the counts and the value.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m1_setObject_replace_other(_ r: Recorder) {
    let m = NSMutableDictionary()
    m.setObject(num(30), forKey: str("zz"))
    r.record("count_first", m.count)
    m.setObject(num(-4), forKey: str("zz"))
    r.record("count_second", m.count)
    r.record("value", int(m.object(forKey: str("zz"))))
}
