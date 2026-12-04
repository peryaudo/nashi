// SPDX-License-Identifier: Apache-2.0
// M9: setObject(_:forKey:) of a key outside the set on a dictionary of init(sharedKeySet:): the count.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_m9_sharedkeyset_set_outside_other(_ r: Recorder) {
    let set = NSDictionary.sharedKeySet(forKeys: [str("a"), str("b")])
    let m = NSMutableDictionary(sharedKeySet: set)
    m.setObject(num(1), forKey: str("a"))
    m.setObject(num(2), forKey: str("z"))
    m.setObject(num(9), forKey: str("outside"))
    r.record("count", m.count)
}
