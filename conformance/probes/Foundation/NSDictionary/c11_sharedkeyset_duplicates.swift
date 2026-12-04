// SPDX-License-Identifier: Apache-2.0
// C11: a dictionary of init(sharedKeySet:) from sharedKeySet(forKeys:) of ["a", "b", "a"]: the count, then after three keys are set.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_c11_sharedkeyset_duplicates(_ r: Recorder) {
    let set = NSDictionary.sharedKeySet(forKeys: [str("a"), str("b"), str("a")])
    let m = NSMutableDictionary(sharedKeySet: set)
    r.record("count", m.count)
    m.setObject(num(1), forKey: str("a"))
    m.setObject(num(2), forKey: str("b"))
    m.setObject(num(3), forKey: str("z"))
    r.record("count_after", m.count)
    r.record("values", ["a", "b", "z"].map { int(m.object(forKey: str($0))) })
}
