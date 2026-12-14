// SPDX-License-Identifier: Apache-2.0
// B11: an NSMutableDictionary put in a Set<AnyHashable> (_toCustomAnyHashable()) and then changed: whether the old contents are still found.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_b11_anyhashable_mutated_in_set(_ r: Recorder) {
    let m = NSMutableDictionary()
    m.setObject(num(1), forKey: str("a"))
    var set = Set<AnyHashable>()
    set.insert(AnyHashable(m))
    m.setObject(num(2), forKey: str("a"))
    r.record("contains_old", set.contains(AnyHashable(["a": 1] as [AnyHashable: AnyHashable])))
}
