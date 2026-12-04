// SPDX-License-Identifier: Apache-2.0
// X2: NSDictionary(dictionary:) of a dictionary made with init(sharedKeySet:): the count and isEqual(_:) the source.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_x2_init_dictionary_shared(_ r: Recorder) {
    let set = NSDictionary.sharedKeySet(forKeys: [str("a"), str("b")])
    let m = NSMutableDictionary(sharedKeySet: set)
    m.setObject(num(1), forKey: str("a"))
    m.setObject(num(2), forKey: str("z"))
    let d = NSDictionary(dictionary: m)
    r.record("count", d.count)
    r.record("equal", d.isEqual(m))
}
