// SPDX-License-Identifier: Apache-2.0
// C11: a dictionary of init(sharedKeySet:) from sharedKeySet(forKeys:) of ["x", "y", "y"]: the count, then after three keys are set.
import Foundation
import ProbeKit

/// A number as an integer, or nil when the object is not an NSNumber.
private func int(_ x: Any?) -> Int? { (x as? NSNumber)?.intValue }

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_c11_sharedkeyset_duplicates_other(_ r: Recorder) {
    let set = NSDictionary.sharedKeySet(forKeys: [str("x"), str("y"), str("y")])
    let m = NSMutableDictionary(sharedKeySet: set)
    r.record("count", m.count)
    m.setObject(num(1), forKey: str("x"))
    m.setObject(num(2), forKey: str("y"))
    m.setObject(num(3), forKey: str("w"))
    r.record("count_after", m.count)
    r.record("values", ["x", "y", "w"].map { int(m.object(forKey: str($0))) })
}
